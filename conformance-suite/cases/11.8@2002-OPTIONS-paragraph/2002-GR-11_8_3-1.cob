      *>--- conformance-case
      *> id: 2002-GR-11_8_3-1
      *> rules: [2002-GR-11.8.3-1, 2002-GR-11.8-p1, 2002-GR-11.8.4.2-3, 2014-GR-11.9.4.2-5]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:11.8.3 GR1 (OPTIONS paragraph). The clauses of the
      *> paragraph apply to the source element that holds them and to
      *> every element contained in it, unless an OPTIONS paragraph of
      *> the contained element overrides them. INNERP has none, so the
      *> STANDARD of OUTERP governs it. DEEPP is contained in NATIVEP,
      *> whose clause says NATIVE, and its own clause says STANDARD.
      *> OUTERN is a program of its own whose clause says NATIVE, and
      *> INNERS, contained in it, says STANDARD. Fails if the clause of
      *> the outermost program governs a contained program that has one.
      *> §2002:8.8.1.3.1.3 item 3: a standard intermediate data item is
      *> rounded to 31 digits when it is moved to a resultant without
      *> ROUNDED, so 1 / 3 * 3 stores 1.00. An arithmetic that keeps
      *> the quotient as a truncated decimal stores 0.99.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INNERP"
           CALL "NATIVEP"
           CALL "OUTERN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V99 VALUE 0.
       01 E PIC 9.99.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = 1 / 3 * 3
           MOVE R TO E
           DISPLAY "INNER " E
           EXIT PROGRAM.
       END PROGRAM INNERP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATIVEP.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       PROCEDURE DIVISION.
       P1.
           CALL "DEEPP"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEEPP.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V99 VALUE 0.
       01 E PIC 9.99.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = 1 / 3 * 3
           MOVE R TO E
           DISPLAY "DEEP  " E
           EXIT PROGRAM.
       END PROGRAM DEEPP.
       END PROGRAM NATIVEP.
       END PROGRAM OUTERP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERN.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       PROCEDURE DIVISION.
       P1.
           CALL "INNERS"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERS.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V99 VALUE 0.
       01 E PIC 9.99.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = 1 / 3 * 3
           MOVE R TO E
           DISPLAY "OVERRIDE " E
           EXIT PROGRAM.
       END PROGRAM INNERS.
       END PROGRAM OUTERN.
