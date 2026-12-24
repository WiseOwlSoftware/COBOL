      *>--- conformance-case
      *> id: suite14_exception_location_section_only
      *> rules: [2002-RV-15.25.2-2, 2014-RV-15.27.2-2, RV-15.30.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:15.27.2 RV2: "If there is a section-name and no
      *> paragraph-name, the section-name is appended followed by a
      *> semicolon and a space character."
      *> The statement stands in a section that holds no paragraph, so
      *> the section-name alone is the second of the three parts. A
      *> compiler that leaves the part empty, or writes OF before the
      *> section-name, prints another line. The third part is the
      *> implementor's, so only its presence is shown.
       >>TURN EC-SIZE CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WMIQU1V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       01 L PIC X(80).
       01 P1 PIC X(12).
       01 P2 PIC X(12).
       01 P3 PIC X(12).
       PROCEDURE DIVISION.
       S-ONE SECTION.
           ADD 5 TO N
               ON SIZE ERROR CONTINUE
           END-ADD
           MOVE FUNCTION EXCEPTION-LOCATION TO L
           UNSTRING L DELIMITED BY "; " INTO P1 P2 P3
           DISPLAY "[" P2 "]"
           IF P3 = SPACES
               DISPLAY "NO LINE IDENTIFIER"
           ELSE
               DISPLAY "LINE IDENTIFIER"
           END-IF
           STOP RUN.
