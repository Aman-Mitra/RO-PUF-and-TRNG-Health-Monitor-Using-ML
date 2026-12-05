`timescale 1ns / 1ps

//============================================================
// UNIFIED RO-PUF / RO-TRNG TOP LEVEL
//
// mode = 1'b0 : PUF operation
// mode = 1'b1 : TRNG operation
//
// start_btn and rst_btn are ACTIVE-HIGH inputs.
// start_btn is synchronized and debounced.
// rst_btn asynchronously asserts reset; reset release is
// synchronized to clk.
//============================================================

module RO_PUF_TRNG_TOP #(
    parameter NUM_RO          = 32,
    parameter PUF_LENGTH      = 8,
    parameter NUM_CHALLENGES  = 8,
    parameter VOTE_SAMPLES    = 5,
    parameter COUNTER_WIDTH   = 20,
    parameter MEAS_CYCLES     = 1000,
    parameter TRNG_WORD       = 8,
    parameter DEBOUNCE_CYCLES = 1000000
)(
    input  wire clk,
    input  wire rst_btn,
    input  wire start_btn,
    input  wire mode,

    output wire [PUF_LENGTH-1:0] puf_response,
    output wire [PUF_LENGTH*VOTE_SAMPLES-1:0] puf_raw_samples,
    output wire [TRNG_WORD-1:0] trng_output,

    output reg  done,
    output wire busy,
    output reg  mode_active
);

    //========================================================
    // RESET: asynchronous assertion, synchronous release
    //========================================================

    reg [1:0] rst_sync;

    always @(posedge clk or posedge rst_btn) begin
        if (rst_btn)
            rst_sync <= 2'b11;
        else
            rst_sync <= {rst_sync[0], 1'b0};
    end

    wire rst = rst_sync[1];

    //========================================================
    // MODE SWITCH SYNCHRONIZER
    // mode=0 -> PUF, mode=1 -> TRNG.
    // The selected mode is latched when start is accepted.
    //========================================================

    reg [1:0] mode_sync;

    always @(posedge clk or posedge rst) begin
        if (rst)
            mode_sync <= 2'b00;
        else
            mode_sync <= {mode_sync[0], mode};
    end

    //========================================================
    // START BUTTON SYNCHRONIZER AND DEBOUNCER
    // Produces one clock-cycle pulse on a debounced press.
    //========================================================

    localparam DB_WIDTH =
        (DEBOUNCE_CYCLES <= 1) ? 1 : $clog2(DEBOUNCE_CYCLES);

    reg [1:0] start_sync;
    reg [DB_WIDTH-1:0] debounce_count;
    reg start_stable;
    reg start_stable_d;

    always @(posedge clk or posedge rst) begin
        if (rst)
            start_sync <= 2'b00;
        else
            start_sync <= {start_sync[0], start_btn};
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            debounce_count <= 0;
            start_stable   <= 1'b0;
        end
        else begin
            if (start_sync[1] == start_stable) begin
                debounce_count <= 0;
            end
            else if ((DEBOUNCE_CYCLES <= 1) ||
                     (debounce_count == DEBOUNCE_CYCLES-1)) begin
                start_stable   <= start_sync[1];
                debounce_count <= 0;
            end
            else begin
                debounce_count <= debounce_count + 1'b1;
            end
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst)
            start_stable_d <= 1'b0;
        else
            start_stable_d <= start_stable;
    end

    wire start_pulse = start_stable & ~start_stable_d;

    //========================================================
    // OPERATION CONTROL / MODE LOCK
    //========================================================

    reg operation_active;

    wire launch_pulse = start_pulse && !operation_active;

    wire puf_start  = launch_pulse && (mode_sync[1] == 1'b0);
    wire trng_start = launch_pulse && (mode_sync[1] == 1'b1);

    // Enable the common oscillator array for the selected job.
    wire ro_enable = operation_active || launch_pulse;

    //========================================================
    // SHARED 32-RO ARRAY
    //========================================================

    wire [NUM_RO-1:0] RO_vector;

    RO_Array #(NUM_RO) RO_ARRAY (.en(ro_enable),.y(RO_vector));

    //========================================================
    // PUF DATAPATH
    //========================================================

    wire puf_done;
    wire puf_busy;

    ROPUF_top #(
        .input_RO(NUM_RO),.PUF_length(PUF_LENGTH),.NUM_CHALLENGES(NUM_CHALLENGES),
        .VOTE_SAMPLES(VOTE_SAMPLES),.COUNTER_WIDTH(COUNTER_WIDTH),.MEAS_CYCLES(MEAS_CYCLES)) 
        PUF_UNIT (.clk(clk),.rst(rst),.RO_input(RO_vector),.puf_start(puf_start),
        .majority_response(puf_response),.raw_samples(puf_raw_samples),.done(puf_done),
        .busy(puf_busy));

    //========================================================
    // TRNG DATAPATH
    //========================================================

    wire trng_word_ready;
    wire trng_busy;

    TRNG_top #(.TRNG_word(TRNG_WORD),.RO_length(NUM_RO)) 
    TRNG_UNIT (.clk(clk),.rst(rst),.RO_input(RO_vector),.start(trng_start),
        .TRNG_output(trng_output),.word_ready(trng_word_ready),
        .busy(trng_busy));

    //========================================================
    // TOP-LEVEL BUSY AND COMPLETION
    // `done` is a one-clock-cycle pulse.
    // PUF completion: puf_done.
    // TRNG completion: trng_word_ready.
    //========================================================

    assign busy = operation_active;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            operation_active <= 1'b0;
            mode_active      <= 1'b0;
            done              <= 1'b0;
        end
        else begin
            done <= 1'b0;

            if (launch_pulse) begin
                operation_active <= 1'b1;
                mode_active      <= mode_sync[1];
            end
            else if (operation_active &&
                     ((mode_active == 1'b0 && puf_done) ||
                      (mode_active == 1'b1 && trng_word_ready))) begin
                operation_active <= 1'b0;
                done              <= 1'b1;
            end
        end
    end

endmodule
