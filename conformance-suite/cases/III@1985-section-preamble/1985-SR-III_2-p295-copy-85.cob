      *>--- conformance-case
      *> id: 1985-SR-III_2-p295-copy-85
      *> rules: [1985-SR-III.2-p295]
      *> accept: [85]
      *> files: [p295id.cpy]
      *> source-format: fixed
      *>---
      *> §1985:III.2 p295: "A COBOL source program commences with the
      *> Identification Division; a COPY statement; or a REPLACE
      *> statement." Here the first statement is a COPY statement, and
      *> the library text it copies holds the Identification Division,
      *> whose PROGRAM-ID paragraph names the program that CALL finds:
      *> the first program of the source, which commences with its own
      *> Identification Division, calls it.
      *> Expected: MAIN, then the line of the program that commences
      *> with COPY, then BACK. A compiler that wants an Identification
      *> Division header in the source text itself does not translate
      *> it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P295MAIN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "MAIN".
           CALL "P295SUB".
           DISPLAY "BACK".
           STOP RUN.
       END PROGRAM P295MAIN.
       COPY p295id.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "COMMENCED WITH COPY".
           EXIT PROGRAM.
       END PROGRAM P295SUB.
