      *>--- conformance-case
      *> id: suite14_call_overflow_phrase_taken
      *> rules: [2002-GR-14.8.4.3-3, 2014-GR-14.9.4.3-3,
      *>    2002-FMT-14.8.4.1, 2014-FMT-14.9.4.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.3 GR3 (§2002:14.8.4.3 GR3): "If the exception
      *> condition is any of the EC-PROGRAM exception conditions and an
      *> ON OVERFLOW or ON EXCEPTION phrase is specified in the CALL
      *> statement, control is transferred to imperative-statement-1."
      *> A program that is not found is such a condition.
      *> The phrase is written ON OVERFLOW, then OVERFLOW without ON.
      *> Leg 1 calls a program that does not exist: the phrase is
      *> executed and the statement after the CALL follows. Leg 2 calls
      *> a contained program: the phrase is ignored. The phrase left
      *> the language in 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W2D498B0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W14NOPGM" USING A
               ON OVERFLOW DISPLAY "1 OVERFLOW"
           END-CALL
           DISPLAY "1 AFTER"
           CALL "W14OVFS" USING A
               OVERFLOW DISPLAY "2 OVERFLOW"
           END-CALL
           DISPLAY "2 AFTER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W14OVFS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC X(3).
       PROCEDURE DIVISION USING L-A.
       SUB-P.
           DISPLAY "SUB " L-A
           GOBACK.
       END PROGRAM W14OVFS.
       END PROGRAM W2D498B0.
