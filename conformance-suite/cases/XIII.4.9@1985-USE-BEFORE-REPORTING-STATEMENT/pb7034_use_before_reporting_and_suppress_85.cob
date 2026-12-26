      *>--- conformance-case
      *> id: pb7034_use_before_reporting_and_suppress_85
      *> rules: [1985-SR-XIII.4.9.3-1, 1985-SR-XIII.4.9.3-2,
      *>     1985-SR-XIII.4.9.3-3, 1985-GR-XIII.4.9.4-3,
      *>     1985-GR-XIII.4.9.4-4, 1985-GR-XIII.4.6.4-1,
      *>     1985-GR-XIII.4.6.4-2, 1985-GR-XIII.4.6.4-3,
      *>     1985-GR-XIII.3.5.6-5, 1985-GR-XIII.4.9.4-1, 1985-GR-XIII.4.9.4-5,
      *>    1985-GR-IV.4.4.2-3]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> clause XIII.4.9.3 SR1 - each USE BEFORE REPORTING follows a
      *> section header in a sentence by itself; SR2 - identifier-1
      *> names a report group, each name in one USE statement only;
      *> SR3 - no GENERATE, INITIATE or TERMINATE in the procedures;
      *> clause XIII.4.9.4 GR3 - U2-PARA is referenced from a
      *> nondeclarative procedure by PERFORM only; GR4 - the procedure
      *> runs just before its group is produced; clause XIII.4.6.4 GR1
      *> to GR3 - SUPPRESS inhibits only the group named in the USE
      *> procedure that executes it, at each execution, with the
      *> presentation of the print lines, the LINE processing, the
      *> NEXT GROUP and the LINE-COUNTER adjustment; clause XIII.3.5.6
      *> GR5 - LINE-COUNTER is not affected by a suppressed group.
      *> SUPPRESS is written with and without PRINTING (clause
      *> XIII.4.6.2).
      *> DERIVATION. No PAGE clause: lines are relative and LINE-
      *> COUNTER counts the print lines (clause XIII.3.10.8 GR4d,
      *> GR6d). K=1: U1 runs before D1 is produced, LINE-COUNTER 0; D1
      *> prints (line 1), LINE-COUNTER 1. K=2: U1 shows LINE-COUNTER 1
      *> and executes SUPPRESS: nothing printed, LINE-COUNTER stays 1.
      *> K=3: SUPPRESS is not executed, so D1 prints on line 2 (the
      *> suppression is not remembered). K=4: D2 has its own USE
      *> procedure, runs with LINE-COUNTER 2, and prints on line 3
      *> although D1 was suppressed earlier. The PERFORM of U2-PARA
      *> shows LINE-COUNTER 3. K=5: U3 suppresses D3 with the bare
      *> SUPPRESS: LINE-COUNTER stays 3. The file holds D1, D3, E4
      *> only.
      *> Fails to translate if a USE form or SUPPRESS form is refused;
      *> or with a suppressed line printed, a counter changed or a
      *> suppression kept.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7034E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7034E.RPT".
           SELECT CHK ASSIGN TO "PB7034E.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-K    PIC 9     VALUE 0.
       01  WS-K-X  PIC X.
       01  WS-LC   PIC 999   VALUE 0.
       01  WS-LC-E PIC ZZ9.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
           02  COLUMN 2 PIC 9 SOURCE WS-K.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "E".
           02  COLUMN 2 PIC 9 SOURCE WS-K.
       01  D3 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "F".
           02  COLUMN 2 PIC 9 SOURCE WS-K.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U1-SEC SECTION.
           USE BEFORE REPORTING D1.
       U1-PARA.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           MOVE WS-K TO WS-K-X.
           DISPLAY "U1 K=" WS-K-X " LC=" WS-LC-E.
           IF WS-K = 2
               SUPPRESS PRINTING
           END-IF.
       U2-SEC SECTION.
           USE BEFORE REPORTING D2.
       U2-PARA.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           MOVE WS-K TO WS-K-X.
           DISPLAY "U2 K=" WS-K-X " LC=" WS-LC-E.
       U3-SEC SECTION.
           USE BEFORE REPORTING D3.
       U3-PARA.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           MOVE WS-K TO WS-K-X.
           DISPLAY "U3 K=" WS-K-X " LC=" WS-LC-E.
           SUPPRESS.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE 1 TO WS-K.
           GENERATE D1.
           PERFORM SHOW-LC.
           MOVE 2 TO WS-K.
           GENERATE D1.
           PERFORM SHOW-LC.
           MOVE 3 TO WS-K.
           GENERATE D1.
           PERFORM SHOW-LC.
           MOVE 4 TO WS-K.
           GENERATE D2.
           PERFORM SHOW-LC.
           PERFORM U2-PARA.
           MOVE 5 TO WS-K.
           GENERATE D3.
           PERFORM SHOW-LC.
           TERMINATE R1.
           CLOSE PRT.
           PERFORM READ-BACK.
           STOP RUN.
       SHOW-LC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           MOVE WS-K TO WS-K-X.
           DISPLAY "G" WS-K-X " LC " WS-LC-E.

       READ-BACK.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF OR CHK-REC = SYM-FF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR
                   ADD 1 TO WS-I
                   IF WS-I NOT > 40
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:2) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
