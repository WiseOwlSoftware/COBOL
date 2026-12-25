      *>--- conformance-case
      *> id: pb6963-pseudo-text-2-separator-space-2002
      *> rules: [SR-7.2.3.3-4, SR-7.2.4.3-4, SR-7.2.2.4-p1,
      *>    2014-SR-7.2.1.3-p1, 2002-SR-7.1.1.3-p1]
      *> accept: {from: 2002}
      *> files: [PB6963L2.cpy]
      *> source-format: fixed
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
           STOP RUN.
