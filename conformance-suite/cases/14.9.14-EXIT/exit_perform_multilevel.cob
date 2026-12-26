*>--- conformance-case
*> id: exit_perform_multilevel
*> rules: [GR-14.9.14.4-5, 2014-GR-14.9.13.3-9, 2002-GR-14.8.13.3-9]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> CA31 (CONFORMANCE-FIX-QUEUE): EXIT PERFORM (no CYCLE) inside a multi-level inline PERFORM VARYING
      *> leaves the WHOLE PERFORM (every AFTER level), ISO 14.9.14.4 GR5a. A multi-level VARYING lowers to
      *> nested loops, so a bare C# break would exit only the innermost — the buggy pre-fix output added the
      *> A=3 pass (11 12 13 21 31 32 33 DONE).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9.
       01 B PIC 9.
       01  A-E PIC X.
       01  B-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 3
                     AFTER B FROM 1 BY 1 UNTIL B > 3
               IF A = 2 AND B = 2
                   EXIT PERFORM
               END-IF
               MOVE A TO A-E
               MOVE B TO B-E
               DISPLAY A-E B-E
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
