*>--- conformance-case
*> id: ec_bound_overflow
*> rules: [GR-8.5.1.9.6-1, GR-13.18.38.4-17, 2014-GR-8.5.1.6.3-p4,
*>    2014-GR-8.5.1.6.3.6-1, 2014-GR-14.6.12.1.5-T14.8,
*>    2014-DOC-A.4.3-1, 2014-FMT-14.9.35.1]
*> accept: [2014]
*> requires: [A.3-46, A.4.4]
*> source-format: free
*>---
      *> EC-BOUND-OVERFLOW (ISO §2023:8.5.1.9.6 GR1; Table 13 Nonfatal): a dynamic-capacity
      *> table (OCCURS DYNAMIC, §2023:8.5.1.9 — COBOL-2014) whose IMPLICIT growth (a receiving
      *> subscript) first crosses its expected capacity (TO integer-5) sets the nonfatal
      *> EC-BOUND-OVERFLOW under CHECKING ON. GR1's "if the change in capacity was implicit
      *> and the expected capacity had already been exceeded before the operation, no
      *> exception shall exist" makes it the FIRST crossing only. Observed via
      *> FUNCTION EXCEPTION-STATUS (§2023:15.33); SET LAST EXCEPTION TO OFF clears it (§2023:14.9.39
      *> Format 13). The growth proceeds regardless (nonfatal), so with checking OFF the
      *> observable result is identical.
      *> S4: a table without the TO phrase has no expected capacity, so growth past its FROM value raises nothing.
      *> S5: a group MOVE that takes a table past its expected capacity (3) by a sending table of 5 raises the condition.
      >>TURN EC-BOUND-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EC-BOUND-OVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 4.
       01 WS-FREE.
          05 WS-F PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CF FROM 2.
       01 WS-SRC.
          05 WS-S PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CS FROM 1 INITIALIZED.
       01 WS-RCV.
          05 WS-R PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CR FROM 1 TO 3 INITIALIZED.
       PROCEDURE DIVISION.
       MAIN-PARA.
      *> grow 2 -> 3: 3 not past expected 4 -> no EC.
           MOVE 11 TO WS-E (3).
           DISPLAY "S1=" FUNCTION EXCEPTION-STATUS.
      *> grow 3 -> 5: first crossing of expected 4 -> EC-BOUND-OVERFLOW (nonfatal).
           MOVE 22 TO WS-E (5).
           DISPLAY "S2=" FUNCTION EXCEPTION-STATUS.
           SET LAST EXCEPTION TO OFF.
      *> grow 5 -> 7: already exceeded before an implicit change -> GR1 no exception.
           MOVE 33 TO WS-E (7).
           DISPLAY "S3=" FUNCTION EXCEPTION-STATUS.
           SET LAST EXCEPTION TO OFF.
           MOVE 44 TO WS-F (9).
           DISPLAY "S4=" FUNCTION EXCEPTION-STATUS.
           MOVE 55 TO WS-S (5).
           SET LAST EXCEPTION TO OFF.
           MOVE WS-SRC TO WS-RCV.
           DISPLAY "S5=" FUNCTION EXCEPTION-STATUS.
           STOP RUN.
