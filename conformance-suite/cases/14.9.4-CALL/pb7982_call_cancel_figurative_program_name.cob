      *>--- conformance-case
      *> id: pb7982_call_cancel_figurative_program_name
      *> rules: [SR-14.9.4.3-2, SR-14.9.5.3-2,
      *>     SR-8.3.3.6.3-1, GR-8.3.3.6.4-3, 2014-SR-14.9.4.2-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7982. "A figurative constant may be used whenever
      *> 'literal' appears in a format" (§2023:8.3.3.6.3 SR1, and the
      *> same words in the older editions, §1985:IV.4.2.2.2.3), and the
      *> rule of literal-1 of CALL and of CANCEL prohibits none: it
      *> asks a nonnumeric literal at 85 and an alphanumeric or
      *> national one later. The length of ALL literal-1 is the
      *> literal's own and of any other figurative constant one
      *> character, so ALL "PB7982B" names the program PB7982B, and
      *> SPACE names no program. PB7982B counts its calls: 1 and 2, and
      *> 1 again after CANCEL ALL "PB7982B" has put it in its initial
      *> state.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7982A.
       PROCEDURE DIVISION.
       MAIN.
           CALL ALL "PB7982B".
           CALL "PB7982B".
           CANCEL ALL "PB7982B".
           CALL ALL "PB7982B".
           CALL SPACE
               ON EXCEPTION DISPLAY "NO PROGRAM"
               NOT ON EXCEPTION DISPLAY "PROGRAM".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7982B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO K.
           DISPLAY "B" K.
           EXIT PROGRAM.
       END PROGRAM PB7982B.
       END PROGRAM PB7982A.
