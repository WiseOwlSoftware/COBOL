*>--- conformance-case
*> id: sr-14_9_46_3-3-terminate-multi-in-when-and-finally
*> rules: [SR-14.9.46.3-3]
*> source-format: free
*> portable: unverified
*>---
      *> 14.9.46.3 SR3: "A TERMINATE statement that specifies more than one report-name shall not be specified in an exception
      *> checking PERFORM statement." The rule names the whole statement, so its WHEN phrase and its FINALLY phrase too, also
      *> inside an IF. TERMINATE of one report is legal there. Each of the two others is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR14946R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "TWA.RPT".
           SELECT FB ASSIGN TO "TWB.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD FA REPORT IS RA.
       FD FB REPORT IS RB.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       REPORT SECTION.
       RD RA.
       01 DA TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "A".
       RD RB.
       01 DB TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       M1.
           PERFORM
               TERMINATE RA
             WHEN EC-REPORT
               IF N = 1
                   TERMINATE RA RB
               END-IF
             FINALLY
               TERMINATE RB RA
           END-PERFORM
           STOP RUN.
