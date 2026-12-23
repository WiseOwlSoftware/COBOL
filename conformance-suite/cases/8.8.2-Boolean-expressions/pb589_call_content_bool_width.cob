*>--- conformance-case
*> id: pb589_call_content_bool_width
*> rules: [GR-14.2.3-9, GR-8.8.2-10]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
      *> The CALL arm of a boolean value with a run-time length. A BY
      *> CONTENT boolean-expression-1 (14.9.4.2 Format 2) crosses as a
      *> value of the length 8.8.2 gives it: rule 9 extends the shorter
      *> operand with boolean zeros and rule 10 takes the length of the
      *> larger. The ANY LENGTH formal takes the argument's length
      *> (14.2.3 GR9, 13.18.2.4 GR1b), so it SHOWS it. B8(1:N) with
      *> N = 3 has 3 positions (8.4.3.3.4 GR5) and B"1111111" has 7:
      *> C1 = 0000000 or 1111111 = [1111111] LEN 7.
      *> C2 - the same slice with a literal length: the same value.
      *> B8's own 8 positions show in neither (kb/Work PB589, PB8441).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB589CCW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B8 PIC 1(8) USAGE BIT VALUE B"00000000".
       01 N  PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB589CS" AS NESTED
                USING BY CONTENT B8(1:N) B-OR B"1111111"
           CALL "PB589CS" AS NESTED
                USING BY CONTENT B8(1:3) B-OR B"1111111"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB589CS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AL PIC 1 ANY LENGTH.
       PROCEDURE DIVISION USING BY REFERENCE AL.
       S1.
           DISPLAY "C=[" AL "] LEN=" FUNCTION LENGTH(AL)
           GOBACK.
       END PROGRAM PB589CS.
       END PROGRAM PB589CCW.
