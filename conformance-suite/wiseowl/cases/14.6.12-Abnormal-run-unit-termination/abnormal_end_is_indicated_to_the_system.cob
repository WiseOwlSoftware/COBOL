      *>--- conformance-case
      *> id: abnormal_end_is_indicated_to_the_system
      *> rules: [GR-14.6.12-p5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.12: "The operating system shall indicate an
      *> abnormal termination of the run unit if such a capability
      *> exists within the operating system." WiseOwl COBOL's
      *> determination: exit code 1 and a message on the standard
      *> error. The exit code is not judged here (the test
      *> FatalEc_InEcFreeMain_RaisesAbnormalTerminationSurface reads
      *> it); the output shows the abnormal end that the indication
      *> belongs to: the fatal condition ends the run unit before the
      *> last DISPLAY. The row is ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABNEND23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  I        PIC 99 VALUE 7.
       01  T.
           05  E    PIC X OCCURS 3 TIMES VALUE "A".
       PROCEDURE DIVISION.
       M1.
           DISPLAY "BEFORE"
           DISPLAY E (I)
           DISPLAY "AFTER"
           STOP RUN.
