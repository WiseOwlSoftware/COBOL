      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6963-pseudo-text-2-separator-space-2002
      *> rules: [SR-7.2.3.3-4, SR-7.2.4.3-4]
      *> accept: [2002, 2014, 2023]
      *> files: [PB6963L2.cpy]
      *>---
      *> kb/Work PB6963 - the separator space of pseudo-text-2 is placed.
      *> §1985:XII.2.3 SR4 (cite.py --check: OK) "Pseudo-text-2 may
      *> contain zero, one, or more text words": the pseudo-text is what
      *> the delimiters bound, so ==_ _== (a separator space between the
      *> delimiters) places one space and ==== places none.
      *> §1985:XII.2.4 GR10 (cite.py --check: OK) "additional spaces may
      *> be introduced only between text words where there already
      *> exists a space": the space the pseudo-text writes is the space
      *> that is placed, and a replacement that holds a literal keeps it
      *> apart from the words beside it.
      *> EXPECTED OUTPUT, DERIVED. The library holds AB(1)C, AB(2)C and
      *> AB(3)C, and the program AB(4)C and AB(5)C, with AB = "A",
      *> C = "C", ABC = "XYZ" (so the glued word ABC is told from the
      *> two words AB and C):
      *>   (1) BY == ==     -> AB C       -> [AC]
      *>   (2) BY ====      -> ABC        -> [XYZ]
      *>   (3) BY == "-" == -> AB "-" C   -> [A-C]
      *>   REPLACE (4) BY == ==     -> AB C  -> <AC>
      *>   REPLACE (5) BY == "-" == -> AB "-" C -> <A-C>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6963S2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AB   PIC X VALUE "A".
       01  C    PIC X VALUE "C".
       01  ABC  PIC XXX VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PB6963L2 REPLACING ==(1)== BY == ==
                                   ==(2)== BY ====
                                   ==(3)== BY == "-" ==.
           REPLACE ==(4)== BY == ==
                   ==(5)== BY == "-" ==.
           DISPLAY "<" AB(4)C ">".
           DISPLAY "<" AB(5)C ">".
           GOBACK.
       END PROGRAM PB6963S2.
      *>--- test
      *> id: pb1353-copy-operand-content
      *> rules: [SR-7.2.3.3-6]
      *> portable: unverified
      *>---
      *> ISO §2023:7.2.3.3 SR6 "Pseudo-text-1 shall contain one or more text-words,
      *> at least one of which shall be neither a separator comma nor a
      *> separator semicolon" (cite.py --check: OK §2023:7.2.3.3 SR6). ==;== names
      *> no text-word: COBOL2572 (kb/Work PB1353), checked on the statement
      *> itself, before the library text is looked for. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1353CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY PB1353BK REPLACING ==;== BY ==AAA==.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: pb1353_replacing_operands_legal
      *> rules: [SR-7.2.3.3-7, SR-7.2.4.3-4, 1985-SR-XII.2.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB1353 - the operand rules REJECT only what they name;
      *> the legal operand forms stay legal. RULES (cite.py --check):
      *>   7.2.4.3 3) pseudo-text-1: "one or more text-words, at least
      *>     one of which shall be neither a separator comma nor a
      *>     separator semicolon"                            -> OK 3)
      *>   7.2.4.3 4) "Pseudo-text-2 shall contain zero, one, or more
      *>     text-words"                                     -> OK 4)
      *>   7.2.2.5 2) a literal INCLUDING its delimiters is one
      *>     text-word, so an == inside it is content        -> OK 2)
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   [A==B] pseudo-text-2 is the one literal "A==B" (a reader
      *>          that ends pseudo-text at the first == splits it).
      *>   [ZZ]   ==XX2 , XX3== holds a separator comma BESIDE words:
      *>          legal, and it matches "XX2, XX3" (comma = space).
      *>   []     ==XX4== BY ==== deletes the word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1353OK85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
           REPLACE ==XX1== BY =="A==B"==
                   ==XX2 , XX3== BY =="ZZ"==
                   ==XX4== BY ====.
       PB4305-LEAD.
           DISPLAY "[" XX1 "]".
           DISPLAY "[" XX2, XX3 "]".
           DISPLAY "[" XX4 "]".
           EXIT PROGRAM.
       END PROGRAM PB1353OK85.
