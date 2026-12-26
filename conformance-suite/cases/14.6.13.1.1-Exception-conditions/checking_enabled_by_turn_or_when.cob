      *>--- conformance-case
      *> id: checking_enabled_by_turn_or_when
      *> rules: [GR-14.6.13.1.1-p9, GR-14.6.13.1.1-p2,
      *>    GR-14.6.13.1.4-2, GR-14.6.13.1.1-p5, GR-14.6.13.1.1-p6,
      *>    GR-14.6.13.1.4-3]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.1: "All exception-names may be specified in
      *> the WHEN phrase of a PERFORM statement or in TURN compiler
      *> directives to enable to enable or disable checking for a
      *> specific exception condition or exception conditions
      *> subordinate to the exception condition that is specified. By
      *> default, checking is not enabled for any exception condition."
      *> The same
      *> STRING statement overflows each time, which is the nonfatal
      *> EC-OVERFLOW-STRING, and the declarative names EC-ALL. 1: no
      *> directive yet, not enabled. 2: enabled by its own name, which
      *> does not enable its sibling EC-OVERFLOW-UNSTRING, the condition
      *> of the UNSTRING statement that leaves characters over. 3:
      *> disabled by it. 4: enabled by the level-2 name EC-OVERFLOW. 4B:
      *> EC-OVERFLOW-STRING alone is disabled, its sibling is not. 5:
      *> disabled by it. 6: enabled by EC-ALL. 7: disabled. 8: the WHEN
      *> phrase enables it for the PERFORM statement. 8B: so does WHEN
      *> EC-ALL, two levels above the name of the condition. 9: after a
      *> PERFORM statement it is not enabled again.
      *> Fails if checking is enabled by default (a line after 1), if a
      *> name does not reach its subordinate conditions (no line after
      *> 4 or 6), if WHEN does not enable (no line after 8), if a WHEN
      *> phrase is matched one level up only (none after 8B) or if ON or
      *> OFF of one name reaches its siblings (two lines after 2, none
      *> after 4B).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECENABLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S        PIC X(5) VALUE "ABCDE".
       01  R        PIC X(2) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       D1-P.
           DISPLAY "  USE " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "1 DEFAULT"
           STRING S DELIMITED BY SIZE INTO R
       >>TURN EC-OVERFLOW-STRING CHECKING ON
           DISPLAY "2 LEVEL-3 ON"
           STRING S DELIMITED BY SIZE INTO R
           UNSTRING S INTO R
       >>TURN EC-OVERFLOW-STRING CHECKING OFF
           DISPLAY "3 LEVEL-3 OFF"
           STRING S DELIMITED BY SIZE INTO R
       >>TURN EC-OVERFLOW CHECKING ON
           DISPLAY "4 LEVEL-2 ON"
           STRING S DELIMITED BY SIZE INTO R
       >>TURN EC-OVERFLOW-STRING CHECKING OFF
           DISPLAY "4B ONE OF ITS NAMES OFF"
           STRING S DELIMITED BY SIZE INTO R
           UNSTRING S INTO R
       >>TURN EC-OVERFLOW CHECKING OFF
           DISPLAY "5 LEVEL-2 OFF"
           STRING S DELIMITED BY SIZE INTO R
       >>TURN EC-ALL CHECKING ON
           DISPLAY "6 LEVEL-1 ON"
           STRING S DELIMITED BY SIZE INTO R
       >>TURN EC-ALL CHECKING OFF
           DISPLAY "7 LEVEL-1 OFF"
           STRING S DELIMITED BY SIZE INTO R
           DISPLAY "8 WHEN"
           PERFORM
               STRING S DELIMITED BY SIZE INTO R
           WHEN EC-OVERFLOW
               DISPLAY "  WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           END-PERFORM
           DISPLAY "8B WHEN LEVEL-1"
           PERFORM
               STRING S DELIMITED BY SIZE INTO R
           WHEN EC-ALL
               DISPLAY "  WHEN "
                   FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           END-PERFORM
           DISPLAY "9 AFTER PERFORM"
           STRING S DELIMITED BY SIZE INTO R
           DISPLAY "DONE"
           STOP RUN.
