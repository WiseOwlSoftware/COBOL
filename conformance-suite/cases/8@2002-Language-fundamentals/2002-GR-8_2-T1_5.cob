      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_5
      *> rules: [2002-GR-8.2-T1.5]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.2 Table 1 row 5: "LC_NUMERIC | Numeric formatting".
      *> §2002:8.2 p13: "The locale categories LC_MESSAGES and
      *> LC_NUMERIC are not used directly by COBOL; however, the
      *> ability to set and query these locale categories is provided
      *> so that applications may use it." The category is set to the
      *> user default locale and to the system default one. The editing
      *> of PIC 9,999.99 gives 1,234.50 after each, whatever separators
      *> the two locales have.
      *> A compiler that does not accept the category in the SET
      *> statement does not compile the program. One that takes the
      *> separators of a picture without the LOCALE phrase from the
      *> category displays others where the locale has others.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM   PIC 9(4)V99 VALUE 1234.50.
       01  WS-ED    PIC 9,999.99.
       PROCEDURE DIVISION.
           SET LOCALE LC_NUMERIC TO USER-DEFAULT
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           SET LOCALE LC_NUMERIC TO SYSTEM-DEFAULT
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
