`default_nettype none

module cache (
    // Global clock.
    input  wire        i_clk,
    // Synchronous active-high reset.
    input  wire        i_rst,
    // External memory interface. See hart interface for details. This
    // interface is nearly identical to the phase 5 memory interface, with the
    // exception that the byte mask (`o_mem_mask`) has been removed. This is
    // no longer needed as the cache will only access the memory at word
    // granularity, and implement masking internally.
    input  wire        i_mem_ready,
    output wire [31:0] o_mem_addr,
    output wire        o_mem_ren,
    output wire        o_mem_wen,
    output wire [31:0] o_mem_wdata,
    input  wire [31:0] i_mem_rdata,
    input  wire        i_mem_valid,
    // Interface to CPU hart. This is nearly identical to the phase 5 hart memory
    // interface, but includes a stall signal (`o_busy`), and the input/output
    // polarities are swapped for obvious reasons.
    //
    // The CPU should use this as a stall signal for both instruction fetch
    // (IF) and memory (MEM) stages, from the instruction or data cache
    // respectively. If a memory request is made (`i_req_ren` for instruction
    // cache, or either `i_req_ren` or `i_req_wen` for data cache), this
    // should be asserted *combinationally* if the request results in a cache
    // miss.
    //
    // In case of a cache miss, the CPU must stall the respective pipeline
    // stage and deassert ren/wen on subsequent cycles, until the cache
    // deasserts `o_busy` to indicate it has serviced the cache miss. However,
    // the CPU must keep the other request lines constant. For example, the
    // CPU should not change the request address while stalling.
    output wire        o_busy,
    // 32-bit read/write address to access from the cache. This should be
    // 32-bit aligned (i.e. the two LSBs should be zero). See `i_req_mask` for
    // how to perform half-word and byte accesses to unaligned addresses.
    input  wire [31:0] i_req_addr,
    // When asserted, the cache should perform a read at the aligned address
    // specified by `i_req_addr` and return the 32-bit word at that address,
    // either immediately (i.e. combinationally) on a cache hit, or
    // synchronously on a cache miss. It is illegal to assert this and
    // `i_dmem_wen` on the same cycle.
    input  wire        i_req_ren,
    // When asserted, the cache should perform a write at the aligned address
    // specified by `i_req_addr` with the 32-bit word provided in
    // `o_req_wdata` (specified by the mask). This is necessarily synchronous,
    // but may either happen on the next clock edge (on a cache hit) or after
    // multiple cycles of latency (cache miss). As the cache is write-through
    // and write-allocate, writes must be applied to both the cache and
    // underlying memory.
    // It is illegal to assert this and `i_dmem_ren` on the same cycle.
    input  wire        i_req_wen,
    // The memory interface expects word (32 bit) aligned addresses. However,
    // WISC-25 supports byte and half-word loads and stores at unaligned and
    // 16-bit aligned addresses, respectively. To support this, the access
    // mask specifies which bytes within the 32-bit word are actually read
    // from or written to memory.
    input  wire [ 3:0] i_req_mask,
    // The 32-bit word to write to memory, if the request is a write
    // (i_req_wen is asserted). Only the bytes corresponding to set bits in
    // the mask should be written into the cache (and to backing memory).
    input  wire [31:0] i_req_wdata,
    // THe 32-bit data word read from memory on a read request.
    output wire [31:0] o_res_rdata
);
    // These parameters are equivalent to those provided in the project
    // 6 specification. Feel free to use them, but hardcoding these numbers
    // rather than using the localparams is also permitted, as long as the
    // same values are used (and consistent with the project specification).
    //
    // 32 sets * 2 ways per set * 16 bytes per way = 1K cache
    localparam O = 4;            // 4 bit offset => 16 byte cache line
    localparam S = 5;            // 5 bit set index => 32 sets
    localparam DEPTH = 2 ** S;   // 32 sets
    localparam W = 2;            // 2 way set associative, NMRU
    localparam T = 32 - O - S;   // 23 bit tag
    localparam D = 2 ** O / 4;   // 16 bytes per line / 4 bytes per word = 4 words per line

    // The following memory arrays model the cache structure. As this is
    // an internal implementation detail, you are *free* to modify these
    // arrays as you please.

    // Backing memory, modeled as two separate ways.
    reg [   31:0] datas0 [DEPTH - 1:0][D - 1:0];
    reg [   31:0] datas1 [DEPTH - 1:0][D - 1:0];
    reg [T - 1:0] tags0  [DEPTH - 1:0];
    reg [T - 1:0] tags1  [DEPTH - 1:0];
    reg [1:0] valid [DEPTH - 1:0];
    reg       lru   [DEPTH - 1:0];

    // There are 32 sets, each set can store 2 ways of data. In total there are 64 locations able to be stored in.
    localparam ST_IDLE         = 3'd0;
    localparam ST_FILL_REQ     = 3'd1;
    localparam ST_FILL_WAIT    = 3'd2;
    localparam ST_WRITE_REQ    = 3'd3;

    reg [2:0] state;

    reg [31:0] miss_addr;
    reg        miss_is_write;
    reg [ 3:0] miss_mask;
    reg [31:0] miss_wdata;
    reg        victim_way;
    reg [1:0]  fill_word_idx;
    reg [31:0] read_data_reg;

    wire [T-1:0] req_tag   = i_req_addr[31:O+S];
    wire [S-1:0] req_set   = i_req_addr[O+S-1:O];
    wire [1:0]   req_word  = i_req_addr[O-1:2];

    wire [31:0] line_word0 = datas0[req_set][req_word];
    wire [31:0] line_word1 = datas1[req_set][req_word];
    wire        hit0       = valid[req_set][0] && (tags0[req_set] == req_tag);
    wire        hit1       = valid[req_set][1] && (tags1[req_set] == req_tag);
    wire        hit        = hit0 || hit1;
    wire [31:0] hit_rdata  = hit0 ? line_word0 : line_word1;

    wire        req_valid  = i_req_ren || i_req_wen;
    wire        miss_now   = (state == ST_IDLE) && req_valid && !hit;

    wire [31:0] mask32 = {
        {8{i_req_mask[3]}},
        {8{i_req_mask[2]}},
        {8{i_req_mask[1]}},
        {8{i_req_mask[0]}}
    };

    function automatic [31:0] apply_mask;
        input [31:0] old_word;
        input [31:0] new_word;
        input [ 3:0] byte_mask;
        reg   [31:0] full_mask;
        begin
            full_mask = {
                {8{byte_mask[3]}},
                {8{byte_mask[2]}},
                {8{byte_mask[1]}},
                {8{byte_mask[0]}}
            };
            apply_mask = (old_word & ~full_mask) | (new_word & full_mask);
        end
    endfunction

    wire [T-1:0] miss_tag  = miss_addr[31:O+S];
    wire [S-1:0] miss_set  = miss_addr[O+S-1:O];
    wire [1:0]   miss_word = miss_addr[O-1:2];
    wire [31:0]  miss_base_addr = {miss_addr[31:O], {O{1'b0}}};

    wire [31:0] fill_addr = miss_base_addr + {28'd0, fill_word_idx, 2'b00};

    wire [31:0] victim_old_word = (victim_way == 1'b0)
        ? datas0[miss_set][miss_word]
        : datas1[miss_set][miss_word];
    wire [31:0] miss_write_word = apply_mask(victim_old_word, miss_wdata, miss_mask);

    assign o_res_rdata = (state == ST_IDLE && i_req_ren && hit) ? hit_rdata : read_data_reg;

    assign o_busy = (state != ST_IDLE) || miss_now;

    assign o_mem_addr = (state == ST_FILL_REQ || state == ST_FILL_WAIT)
        ? fill_addr
        : miss_addr;

    assign o_mem_ren = (state == ST_FILL_REQ) && i_mem_ready;
    assign o_mem_wen = (state == ST_WRITE_REQ) && i_mem_ready;
    assign o_mem_wdata = miss_write_word;

    integer s;
    integer widx;
    always @(posedge i_clk) begin
        if (i_rst) begin
            state <= ST_IDLE;
            miss_addr <= 32'd0;
            miss_is_write <= 1'b0;
            miss_mask <= 4'd0;
            miss_wdata <= 32'd0;
            victim_way <= 1'b0;
            fill_word_idx <= 2'd0;
            read_data_reg <= 32'd0;
            for (s = 0; s < DEPTH; s = s + 1) begin
                valid[s] <= 2'b00;
                lru[s] <= 1'b0;
                tags0[s] <= {T{1'b0}};
                tags1[s] <= {T{1'b0}};
                for (widx = 0; widx < D; widx = widx + 1) begin
                    datas0[s][widx] <= 32'd0;
                    datas1[s][widx] <= 32'd0;
                end
            end
        end else begin
            case (state)
                ST_IDLE: begin
                    if (i_req_wen && hit) begin
                        if (hit0) begin
                            datas0[req_set][req_word] <= apply_mask(datas0[req_set][req_word], i_req_wdata, i_req_mask);
                            lru[req_set] <= 1'b1;
                        end else begin
                            datas1[req_set][req_word] <= apply_mask(datas1[req_set][req_word], i_req_wdata, i_req_mask);
                            lru[req_set] <= 1'b0;
                        end
                        miss_addr <= i_req_addr;
                        miss_is_write <= 1'b1;
                        miss_mask <= i_req_mask;
                        miss_wdata <= i_req_wdata;
                        victim_way <= hit1;
                        state <= ST_WRITE_REQ;
                    end else if (i_req_ren && hit) begin
                        read_data_reg <= hit_rdata;
                        if (hit0) begin
                            lru[req_set] <= 1'b1;
                        end else begin
                            lru[req_set] <= 1'b0;
                        end
                    end else if (req_valid && !hit) begin
                        miss_addr <= i_req_addr;
                        miss_is_write <= i_req_wen;
                        miss_mask <= i_req_mask;
                        miss_wdata <= i_req_wdata;

                        if (!valid[req_set][0]) begin
                            victim_way <= 1'b0;
                        end else if (!valid[req_set][1]) begin
                            victim_way <= 1'b1;
                        end else begin
                            victim_way <= lru[req_set];
                        end

                        fill_word_idx <= 2'd0;
                        state <= ST_FILL_REQ;
                    end
                end

                ST_FILL_REQ: begin
                    if (i_mem_ready) begin
                        state <= ST_FILL_WAIT;
                    end
                end

                ST_FILL_WAIT: begin
                    if (i_mem_valid) begin
                        if (victim_way == 1'b0) begin
                            datas0[miss_set][fill_word_idx] <= i_mem_rdata;
                        end else begin
                            datas1[miss_set][fill_word_idx] <= i_mem_rdata;
                        end

                        if (fill_word_idx == D - 1) begin
                            if (victim_way == 1'b0) begin
                                tags0[miss_set] <= miss_tag;
                                valid[miss_set][0] <= 1'b1;
                            end else begin
                                tags1[miss_set] <= miss_tag;
                                valid[miss_set][1] <= 1'b1;
                            end

                            if (miss_is_write) begin
                                if (victim_way == 1'b0) begin
                                    datas0[miss_set][miss_word] <= apply_mask(
                                        (miss_word == fill_word_idx) ? i_mem_rdata : datas0[miss_set][miss_word],
                                        miss_wdata,
                                        miss_mask
                                    );
                                    lru[miss_set] <= 1'b1;
                                end else begin
                                    datas1[miss_set][miss_word] <= apply_mask(
                                        (miss_word == fill_word_idx) ? i_mem_rdata : datas1[miss_set][miss_word],
                                        miss_wdata,
                                        miss_mask
                                    );
                                    lru[miss_set] <= 1'b0;
                                end
                                state <= ST_WRITE_REQ;
                            end else begin
                                read_data_reg <= (miss_word == fill_word_idx)
                                    ? i_mem_rdata
                                    : ((victim_way == 1'b0) ? datas0[miss_set][miss_word] : datas1[miss_set][miss_word]);
                                if (victim_way == 1'b0) begin
                                    lru[miss_set] <= 1'b1;
                                end else begin
                                    lru[miss_set] <= 1'b0;
                                end
                                state <= ST_IDLE;
                            end
                        end else begin
                            fill_word_idx <= fill_word_idx + 2'd1;
                            state <= ST_FILL_REQ;
                        end
                    end
                end

                ST_WRITE_REQ: begin
                    if (i_mem_ready) begin
                        state <= ST_IDLE;
                    end
                end

                default: begin
                    state <= ST_IDLE;
                end
            endcase
        end
    end
endmodule

`default_nettype wire

