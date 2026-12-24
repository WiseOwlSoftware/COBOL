      *>--- conformance-case
      *> id: suite14_flag_native_arithmetic_contained_program
      *> rules: [2014-GR-7.3.13.3-1, 2002-GR-7.2.12.3-1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-4, 2014-A.3-10, 2014-A.4.2]
      *> source-format: fixed
      *>---
      *> §2014:7.3.13.3 GR1: "when ARITHMETIC IS STANDARD has been
      *> specified or implied for the source unit"
      *> The containing program specifies ARITHMETIC IS STANDARD, which
      *> applies to the contained program too. The ADD statement there
      *> has an operand of usage BINARY-LONG, for which native
      *> arithmetic is used, and is flagged. The warning changes no
      *> result.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W4S264M.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W4S264M2"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W4S264M2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE BINARY-LONG VALUE 7.
       01 R PIC 99 VALUE 1.
       01 RE PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-NATIVE-ARITHMETIC ON
           ADD B TO R
           MOVE R TO RE
           DISPLAY RE.
       END PROGRAM W4S264M2.
       END PROGRAM W4S264M.
