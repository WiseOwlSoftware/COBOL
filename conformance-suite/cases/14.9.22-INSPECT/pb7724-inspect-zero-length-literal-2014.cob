*>--- conformance-case
*> id: pb7724-inspect-zero-length-literal-2014
*> rules: [SR-14.9.22.3-3]
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7724IZ.
      *> COBOL-2014, 14.9.21.2 SR3: "Literal-1, literal-2, literal-3, literal-4, or literal-5
      *> shall not be a zero-length literal."  The sentence is the same in 14.9.22.3 SR3 of
      *> COBOL-2023; COBOL-2002 has no zero-length literal (8.3.1.2.1.2 SR1).
      *> The refusal cites the rule of the edition in force (kb/Work PB7724).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "abab".
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT W TALLYING N FOR ALL "".
           STOP RUN.
