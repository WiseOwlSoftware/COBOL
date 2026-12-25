      *>--- conformance-case
      *> id: cd_record_initial_and_static
      *> rules: [2002-GR-8.6.3-p5, 2002-GR-8.6.3-p6]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:8.6.3: data items "defined in the file, working-
      *> storage, and communication sections of an initial program
      *> are initial items", which "are set to their initial state
      *> each time an initial program is activated"; those of the
      *> communication section of another program are static items
      *> and persist to the CANCEL of the program.
      *> The initial state is that of the VALUE clause
      *> (§2002:14.5.2.1.2.1, §2002:13.16.61.3 GR4), and the first
      *> record description entry of a CD can have one (§2002:A.1.2.2
      *> SR5; an input CD has 87 positions).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSMAIN.
       PROCEDURE DIVISION.
       M-P.
           CALL "CDSINI"
           CALL "CDSINI"
           CALL "CDSSTA"
           CALL "CDSSTA"
           CANCEL "CDSSTA"
           CALL "CDSSTA"
           STOP RUN.
       END PROGRAM CDSMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSINI IS INITIAL PROGRAM.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD IN-CD FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           MESSAGE COUNT IS IN-CNT.
       01 IN-REC.
          05 IN-WORD PIC X(5) VALUE "FIRST".
          05 FILLER PIC X(82) VALUE SPACES.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "INITIAL " IN-WORD
           MOVE "LAST " TO IN-WORD
           EXIT PROGRAM.
       END PROGRAM CDSINI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSSTA.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD IN-CD FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           MESSAGE COUNT IS IN-CNT.
       01 IN-REC.
          05 IN-WORD PIC X(5) VALUE "FIRST".
          05 FILLER PIC X(82) VALUE SPACES.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "STATIC " IN-WORD
           MOVE "LAST " TO IN-WORD
           EXIT PROGRAM.
       END PROGRAM CDSSTA.
