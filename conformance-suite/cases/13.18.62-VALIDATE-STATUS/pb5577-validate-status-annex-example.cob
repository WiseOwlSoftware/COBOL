      *>--- conformance-case
      *> id: pb5577-validate-status-annex-example
      *> rules: [GR-13.18.62.4-2, GR-13.18.62.4-3, GR-13.18.62.4-4,
      *>    GR-13.18.62.4-5, GR-13.18.62.4-6, GR-13.18.62.4-7,
      *>    GR-13.18.62.4-8, GR-14.9.50.4-6, 2014-FMT-13.16.1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The worked example of ISO/IEC 1989:2002 E.19.7.1 (USAGE DISPLAY
      *> items), with the messages named so they can be displayed and the
      *> redefining FILLER given the PICTURE §2023:13.16.3 SR8 requires
      *> (the annex is informative and omits it). Expected values from the
      *> normative rules, per input:
      *>  1 "01SMITH": IN-TYPE valid -> NO ERROR (GR3); IN-NAME valid ->
      *>    no clause takes effect, initialized (GR6); IN-WEEK valid.
      *>  2 "1ASmith": IN-TYPE invalid on format -> ERROR (GR2); its
      *>    DEFAULT 1 selects format 1 (§2002:13.16.16.3 GR1); lower case
      *>    fails CLASS ALPHA-UPPER -> ERROR ON CONTENT; IN-WEEK (3) 99 is
      *>    an INVALID value (content), flag 1 there (GR8).
      *>  3 "02": IN-NAME is not processed (PRESENT WHEN IN-TYPE = 0 OR
      *>    1), so its message is initialized (GR7); IN-WEEK (2) 05 >
      *>    IN-WEEK (3) 03 is invalid on relation, flag 1 there.
      *>  4 "05": format 2; IN-NAME and IN-WEEK are not processed, so the
      *>    name message and every flag are initialized (GR7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E19.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS ALPHA-UPPER IS "A" THRU "Z" " ".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  INPUT-RECORD.
           03  IN-TYPE         PIC 99
                                   DEFAULT 1.
           03  IN-REC-FORMAT-1 PRESENT WHEN IN-TYPE = 0 OR 1 OR 2.
               05  IN-NAME       PIC A(20)
                                    PRESENT WHEN IN-TYPE = 0 OR 1
                                    CLASS IS ALPHA-UPPER
                                    DESTINATION OUT-NAME.
               05  FILLER REDEFINES IN-NAME PIC X(20)
                                    PRESENT WHEN IN-TYPE = 2
                                    DESTINATION OUT-NAME.
                   88               VALUE SPACES IS VALID.
               05  IN-WEEK       PIC 99  OCCURS 5
                   VARYING IN-WEEK-NO FROM 1, IN-NEXT-WEEK-NO FROM 2
                   INVALID WHEN IN-WEEK-NO < 5
                   AND IN-WEEK (IN-WEEK-NO) > IN-WEEK (IN-NEXT-WEEK-NO)
                   DESTINATION OUT-WEEK (IN-WEEK-NO).
                  88  VALUES 0, 53 THRU 99 ARE INVALID.
           03  IN-REC-FORMAT-2 REDEFINES IN-REC-FORMAT-1
                                           PRESENT WHEN IN-TYPE > 2.
               05  IN-PAY                PIC ZZ,ZZZ.ZZ.
                    88  IN-PAY-OK  VALUES "10,000.00" THRU "20,000.00"
                                   ARE VALID.
                    88                    VALUES "20,000.01" THRU
                                          "30,000.00" ARE VALID
                                          WHEN IN-TYPE = 8.
               05  IN-CODE                PIC AX(3)9(4)
                                          PRESENT WHEN
                                          IN-CODE NOT = "UNKNOWN".
               05  FILLER           PIC X(13).
       01  TARGET-AREA.
           05  OUT-NAME       PIC X(20).
           05  OUT-WEEK       PIC 99 COMP   OCCURS 5.
       01  VALIDATE-MESSAGES.
           03  MSG-TYPE PIC X(40)
                          VALIDATE-STATUS
                            "Unknown Record Type  -  1 assumed"
                            WHEN ERROR FOR IN-TYPE
                          VALIDATE-STATUS "Record type Accepted"
                            WHEN NO ERROR FOR IN-TYPE.
           03  MSG-NAME PIC X(40)
                          VALIDATE-STATUS "Name not alphabetic"
                            WHEN ERROR ON FORMAT FOR IN-NAME
                          VALIDATE-STATUS
                            "Lower-case not allowed in name"
                            WHEN ERROR ON CONTENT FOR IN-NAME
                          VALIDATE-STATUS
                            "Name not allowed in this case"
                            WHEN ERROR ON RELATION FOR IN-NAME.
           03  W-ERROR-FLAG   PIC 9   COMP  OCCURS 5
                          VALIDATE-STATUS 1 WHEN ERROR FOR IN-WEEK.
       PROCEDURE DIVISION.
           MOVE "01SMITH               0102030405" TO INPUT-RECORD
           PERFORM SHOW
           MOVE "1ASmith               0102990405" TO INPUT-RECORD
           PERFORM SHOW
           MOVE "02                    0105030405" TO INPUT-RECORD
           PERFORM SHOW
           MOVE "05 1,234.56ABCD1234             " TO INPUT-RECORD
           PERFORM SHOW
           STOP RUN.
       SHOW.
           MOVE ALL "*" TO VALIDATE-MESSAGES
           VALIDATE INPUT-RECORD
           DISPLAY "[" MSG-TYPE "]"
           DISPLAY "[" MSG-NAME "] " W-ERROR-FLAG (1) W-ERROR-FLAG (2)
               W-ERROR-FLAG (3) W-ERROR-FLAG (4) W-ERROR-FLAG (5).
