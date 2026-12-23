*>--- conformance-case
*> id: pb7934-concat-one-element-table
*> rules: [AR-15.3-p8, FMT-15.18.2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7934 - ONE is a table of one element whatever the run time
*> does, so CONCAT(ONE(ALL)) is CONCAT(ONE(1)) ("as if each table element
*> associated with that subscript position were specified", 15.3), and
*> CONCAT's format requires argument-2 (15.18.2). The conforming twin, over
*> a table with a run-time count, is pb7934_all_subscript_run_time_count.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7934R.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 ONE PIC X(3) OCCURS 1 TIMES.
01 S PIC X(10).
PROCEDURE DIVISION.
MAIN.
    MOVE "abc" TO ONE(1)
    MOVE FUNCTION CONCAT(ONE(ALL)) TO S
    DISPLAY S
    STOP RUN.
