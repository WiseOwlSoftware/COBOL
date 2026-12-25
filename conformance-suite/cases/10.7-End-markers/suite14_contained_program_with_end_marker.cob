      *>--- conformance-case
      *> id: suite14_contained_program_with_end_marker
      *> rules: [SR-10.7.3-1, 2014-SR-10.7.2-1, 2002-SR-10.6.2-1,
      *>    1985-GR-X.2.5.4-1, 1985-SR-X.2.3.2-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:10.7.2 SR1: "An end marker shall be present in every
      *> source unit that contains, is contained in, or precedes another
      *> source unit."
      *> The contained program has its end marker. The control of the
      *> case without it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5WIN1T.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W5WIN1T2"
           STOP RUN.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. W5WIN1T2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "INNER".
       END PROGRAM W5WIN1T2.
       END PROGRAM W5WIN1T.
