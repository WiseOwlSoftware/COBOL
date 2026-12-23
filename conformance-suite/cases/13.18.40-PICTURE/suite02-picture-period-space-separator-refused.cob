*>--- conformance-case
*> id: suite02-picture-period-space-separator-refused
*> rules: [SR-13.18.40.3-7, 2014-SR-8.3.2-8, 2014-SR-13.18.40.2-7]
*> source-format: free
*> portable: unverified
*>---
      *> The refusal twin of suite02-picture-period-then-space-then-separator:
      *> the character-string ZZ9. with a space before the separator period.
      *> §2023:13.18.40.3 SR7 (§2014:13.18.40.2 SR7 the same): the PICTURE
      *> clause "shall be followed immediately (without an intervening
      *> separator space) by the separator period". Only COBOL-2002 allows
      *> the space (§2002:F.2 item 101: "one or more spaces may precede the
      *> following separator period"); the same item says it "was unclear in
      *> the previous standard", so COBOL-85 keeps the refusal
      *> (§1985:VI.5.9.5 GR5). Refused COBOL2419 at 85, 2014 and 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02PSPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EDITED PIC ZZ9. .
       PROCEDURE DIVISION.
       MAIN.
           MOVE 5 TO EDITED
           DISPLAY "[" EDITED "]"
           STOP RUN.
