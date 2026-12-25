*>--- conformance-case
*> id: suite14_expected_capacity_exceeded
*> rules: [GR-14.9.39.4-30, 2014-GR-8.5.1.6.3.6-1,
*>    2014-GR-14.6.12.1.5-T14.11, 2014-DOC-A.4.3-3,
*>    2014-DOC-A.4.3-1, 2014-GR-13.18.38.3-17,
*>    GR-14.6.13.1.6-T13.12, 2014-GR-14.9.35.3-30,
*>    2014-SR-14.9.35.2-30, SR-14.9.39.3-30]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.4]
*> source-format: free
*>---
      *> SET of the capacity of a dynamic-capacity table FROM 2 TO 6. A
      *> new capacity above 6, the expected maximum, sets the nonfatal
      *> EC-BOUND-SET, and the capacity is changed all the same
      *> (§2023:14.9.39.4 GR30, §2014:14.9.35.3 GR30): 9, 10 and again 9
      *> raise it; 4 does not, and 6, which is that maximum and does not
      *> exceed it, does not.
      *> DOWN BY 100 gives the minimum, 2. The capacity seen inside the
      *> declarative is not shown, because no rule gives the order of the
      *> change and the condition.
      >>TURN EC-BOUND-SET CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14EXCP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 6.
       01 WS-A PIC 9(4) VALUE 9.
       01  WS-CAP-E PIC ZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-BS SECTION.
           USE AFTER EC EC-BOUND-SET.
       D-BS-P.
           DISPLAY "BS-DECL".
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-P.
           SET WS-CAP TO 4.
           DISPLAY "S1=" FUNCTION EXCEPTION-STATUS.
           MOVE WS-CAP TO WS-CAP-E
           DISPLAY "C1=" WS-CAP-E.
           SET WS-CAP TO WS-A.
           DISPLAY "S2=" FUNCTION EXCEPTION-STATUS.
           MOVE WS-CAP TO WS-CAP-E
           DISPLAY "C2=" WS-CAP-E.
           SET LAST EXCEPTION TO OFF.
           SET WS-CAP UP BY 1.
           DISPLAY "S3=" FUNCTION EXCEPTION-STATUS.
           MOVE WS-CAP TO WS-CAP-E
           DISPLAY "C3=" WS-CAP-E.
           SET LAST EXCEPTION TO OFF.
           SET WS-CAP DOWN BY 1.
           DISPLAY "S4=" FUNCTION EXCEPTION-STATUS.
           MOVE WS-CAP TO WS-CAP-E
           DISPLAY "C4=" WS-CAP-E.
           SET LAST EXCEPTION TO OFF.
           SET WS-CAP DOWN BY 5.
           DISPLAY "S5=" FUNCTION EXCEPTION-STATUS.
           MOVE WS-CAP TO WS-CAP-E
           DISPLAY "C5=" WS-CAP-E.
           SET WS-CAP DOWN BY 100.
           DISPLAY "S6=" FUNCTION EXCEPTION-STATUS.
           MOVE WS-CAP TO WS-CAP-E
           DISPLAY "C6=" WS-CAP-E.
           SET WS-CAP TO 6.
           DISPLAY "S7=" FUNCTION EXCEPTION-STATUS.
           MOVE WS-CAP TO WS-CAP-E
           DISPLAY "C7=" WS-CAP-E.
           STOP RUN.
