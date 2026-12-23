      *>--- conformance-case
      *> id: pb7806-contained-program-without-end-marker
      *> rules: [SR-10.7.3-1, 2002-SR-10.6.2-1, 2014-SR-10.7.2-1,
      *>    1985-GR-X.2.5.4-1, 2014-GR-10.3-p1, 2014-FMT-10.6.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO SR1 of the end markers (2002 10.6.2, 2014 10.7.2, 2023
      *> 10.7.3): "An end marker shall be present in every source unit
      *> that contains, is contained in, or precedes another source
      *> unit." 1985 X.2.5.4 GR1 says it of nested programs. PB7806I is
      *> contained in PB7806O and has none; the marker of PB7806O is
      *> there, and pb7806_contained_program_with_end_marker has both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7806O.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB7806I".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7806I.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "INNER".
           EXIT PROGRAM.
       END PROGRAM PB7806O.
