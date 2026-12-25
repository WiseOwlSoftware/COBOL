      *>--- conformance-case
      *> id: 1985-SR-IV_4_3_8_1-L2_8
      *> rules: [1985-SR-IV.4.3.8.1-L2.8, 1985-SR-IV.4.3.8.1-3,
      *>    1985-GR-VII.3.7.4-9]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the LINAGE clauses
      *>    of the two files and the reference are in the program"}
      *> control: 1985-SR-IV_4_3_8_1-L2_8-control
      *>---
      *> §1985:IV.4.3.8.1, qualification rule 8: "LINAGE-COUNTER must
      *> be qualified each time it is referenced if more than one file
      *> description entry containing a LINAGE clause has been
      *> specified in the source program." The first reference is
      *> qualified and the marked one is not.
      *> A compiler that takes the file of the first reference for the
      *> second fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE1 ASSIGN TO "lcqa85.txt".
           SELECT PFILE2 ASSIGN TO "lcqb85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE1 LINAGE IS 20 LINES.
       01  P1-REC PIC X(20).
       FD  PFILE2 LINAGE IS 30 LINES.
       01  P2-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PFILE1 PFILE2.
           IF LINAGE-COUNTER OF PFILE1 = 1 DISPLAY "FIRST".
<<         IF LINAGE-COUNTER = 1 DISPLAY "ONE".
           CLOSE PFILE1 PFILE2.
           STOP RUN.
