      *>--- conformance-case
      *> id: 2002-GR-14_6_7-2-2
      *> rules: [2002-GR-14.6.7-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.6.7 GR2: "When the value of literal-1 is greater
      *> than the value of literal-2 in the collating sequence in
      *> effect at runtime, the EC-RANGE-INVALID exception condition
      *> is set to exist, and, upon completion of any exception
      *> processing, execution proceeds as if the range of values
      *> were empty." In STANDARD-1 "7" is greater than "4", so the
      *> declarative runs and WHEN OTHER is chosen, also for 5, which
      *> lies between them. The range "4" THRU "7" holds 5 and raises
      *> nothing.
      *> The alphabet may be the native one, or a locale's (its
      *> category LC_COLLATE). What lies between two characters is
      *> then not the text's, but a range from A to A holds A and not
      *> B.
           >>TURN EC-RANGE-INVALID CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNGINV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET OWN-SEQ IS NATIVE
           ALPHABET LOC-SEQ IS LOCALE
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CHR PIC X VALUE "5".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INVALID.
       H-P.
           DISPLAY "  RAISED".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "7 TO 4"
           EVALUATE CHR
               WHEN "7" THRU "4" IN ISO-SEQ
                   DISPLAY "  IN"
               WHEN OTHER
                   DISPLAY "  OUT"
           END-EVALUATE
           DISPLAY "4 TO 7"
           EVALUATE CHR
               WHEN "4" THRU "7" IN ISO-SEQ
                   DISPLAY "  IN"
               WHEN OTHER
                   DISPLAY "  OUT"
           END-EVALUATE
           MOVE "A" TO CHR
           DISPLAY "A TO A, CHARACTER A"
           PERFORM ONE-CHARACTER
           MOVE "B" TO CHR
           DISPLAY "A TO A, CHARACTER B"
           PERFORM ONE-CHARACTER
           STOP RUN.
       ONE-CHARACTER.
           EVALUATE CHR
               WHEN "A" THRU "A" IN OWN-SEQ
                   DISPLAY "  NATIVE IN"
               WHEN OTHER
                   DISPLAY "  NATIVE OUT"
           END-EVALUATE
           EVALUATE CHR
               WHEN "A" THRU "A" IN LOC-SEQ
                   DISPLAY "  LOCALE IN"
               WHEN OTHER
                   DISPLAY "  LOCALE OUT"
           END-EVALUATE.
