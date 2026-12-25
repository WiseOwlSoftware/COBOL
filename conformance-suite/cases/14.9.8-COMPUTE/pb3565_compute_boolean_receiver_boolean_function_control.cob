*>--- conformance-case
*> id: pb3565_compute_boolean_receiver_boolean_function_control
*> rules: [SR-14.9.8.3-2, RV-15.13.1-p2, 2014-SR-14.9.7.2-2,
*>    2014-RV-15.12-p2, 2002-RV-15.11-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of pb3565-compute-numeric-receiver-boolean-function:
      *> the receiving item is an elementary boolean data item. The value
      *> is the binary value of 5 in eight boolean positions
      *> (§2023:15.13.1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3565NRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 1(8).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE N = FUNCTION BOOLEAN-OF-INTEGER(5, 8)
           IF N = B"00000101" DISPLAY "BOOLEAN 5" ELSE DISPLAY "WRONG" END-IF
           STOP RUN.
