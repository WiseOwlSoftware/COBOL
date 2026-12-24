      *>--- conformance-case
      *> id: SR-13_18_62_3-7
      *> rules: [SR-13.18.62.3-7, 2014-GR-13.18.62.3-8,
      *>    2014-SR-13.18.62.2-7]
      *> accept: {from: 2014}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.62.3 SR7 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if a clause under OCCURS is refused for an item that is
      *> itself subject to OCCURS, or its occurrences are not matched
      *> one by one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IN-REC.
           05  IN-X            PIC 9 OCCURS 3.
       01  STATUS-REC.
           05  ST-2-ERR        PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR
               ON FORMAT FOR IN-X (2).
           05  ST-1-OK         PIC X
               VALIDATE-STATUS IS "N" WHEN NO ERROR
               ON FORMAT FOR IN-X (1).
           05  ST-3-OK         PIC X
               VALIDATE-STATUS IS "N" WHEN NO ERROR
               ON FORMAT FOR IN-X (3).
       01  ERR-TAB.
           05  ERR-T           PIC X OCCURS 3
               VALIDATE-STATUS IS "E" WHEN ERROR
               ON FORMAT FOR IN-X.
       01  OK-TAB.
           05  OK-T            PIC X OCCURS 3
               VALIDATE-STATUS IS "N" WHEN NO ERROR
               ON FORMAT FOR IN-X.
       PROCEDURE DIVISION.
           MOVE "1A3" TO IN-REC
           VALIDATE IN-REC
           DISPLAY ST-1-OK ST-2-ERR ST-3-OK
           DISPLAY OK-T (1) ERR-T (2) OK-T (3)
           STOP RUN.
