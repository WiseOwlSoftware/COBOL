      *>--- conformance-case
      *> id: 2014-RV-15_44_3-1
      *> rules: [2014-RV-15.44.3-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.44.3 RV1 (INTEGER-OF-FORMATTED-DATE function). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r24 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOFDWKCB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10).
       01 W8  PIC X(8) VALUE "2020W537".
       01 C15 PIC X(15) VALUE "19950215T235959".
       01 C18 PIC X(18) VALUE "1995-046T00:00:00Z".
       01 C25 PIC X(25) VALUE "1995-W07-3T23:59:59+14:00".
       01 R PIC 9(7).
       01 E PIC Z(6)9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "1601-W01-1" TO W10
           COMPUTE R = FUNCTION
               INTEGER-OF-FORMATTED-DATE("YYYY-Www-D" W10)
           MOVE R TO E
           DISPLAY "WK1=" E
           MOVE "1995-W07-3" TO W10
           COMPUTE R = FUNCTION
               INTEGER-OF-FORMATTED-DATE("YYYY-Www-D" W10)
           MOVE R TO E
           DISPLAY "WK2=" E
           COMPUTE R = FUNCTION
               INTEGER-OF-FORMATTED-DATE("YYYYWwwD" W8)
           MOVE R TO E
           DISPLAY "WK3=" E
           COMPUTE R = FUNCTION
               INTEGER-OF-FORMATTED-DATE("YYYYMMDDThhmmss" C15)
           MOVE R TO E
           DISPLAY "CB1=" E
           COMPUTE R = FUNCTION
               INTEGER-OF-FORMATTED-DATE("YYYY-DDDThh:mm:ssZ" C18)
           MOVE R TO E
           DISPLAY "CB2=" E
           COMPUTE R = FUNCTION INTEGER-OF-FORMATTED-DATE(
               "YYYY-Www-DThh:mm:ss+hh:mm" C25)
           MOVE R TO E
           DISPLAY "CB3=" E
           STOP RUN.
