      *>--- conformance-case
      *> id: pb8026_directives_pushed_and_popped_across_copy
      *> rules: [GR-7.3.4-3, GR-7.3.20.4-3, GR-7.3.22.4-2]
      *> accept: {from: 2023}
      *> files: [PB8026L.cpy, PB8026M.cpy]
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.4 GR3: "If ALL is specified, the state of all of the
      *> directives that were previously stored by a PUSH directive and were
      *> not removed by a POP directive shall be restored." The PUSH ALL
      *> stands in one library text and the POP ALL in another: the
      *> compilation variable is 1 again (DEFINE), a size error is checked
      *> again (TURN), so the declarative runs once more, and fixed form is
      *> the state of the SOURCE FORMAT directive. The format in effect
      *> after the second COPY statement is that of the statement
      *> (§2023:7.3.24.3 GR5), so a SOURCE FORMAT directive follows it.
      *> Fails if the POP ALL restores nothing: ONE and the second
      *> CHECKED are missing.
       >>DEFINE VV AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8026G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Z  PIC 9 VALUE 0.
       01  R  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-SECTION SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY "CHECKED"
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
       >>TURN EC-SIZE CHECKING ON
           DISPLAY "BEFORE"
           COMPUTE R = 1 / Z
           COPY PB8026L.
       >>TURN EC-SIZE CHECKING OFF
       >>DEFINE VV AS 2 OVERRIDE
       >>IF VV = 2
           DISPLAY "TWO"
       >>END-IF
       >>SOURCE FORMAT IS FREE
COPY PB8026M.
       >>SOURCE FORMAT IS FIXED
       >>IF VV = 1
           DISPLAY "ONE"
       >>END-IF
           COMPUTE R = 1 / Z
           DISPLAY "AFTER"
           STOP RUN.
