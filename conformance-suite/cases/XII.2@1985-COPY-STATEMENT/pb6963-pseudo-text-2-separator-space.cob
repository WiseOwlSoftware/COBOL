      *>--- conformance-case
      *> id: pb6963-pseudo-text-2-separator-space
      *> rules: [1985-SR-XII.2.3-4, 1985-GR-XII.2.4-10,
      *>    1985-GR-III.2-L4.1, 1985-GR-III.2-p229]
      *> accept: [85, 2002]
      *> files: [PB6963LB.cpy]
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
       PROGRAM-ID. PB6963SP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AB   PIC X VALUE "A".
       01  C    PIC X VALUE "C".
       01  ABC  PIC XXX VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PB6963LB REPLACING ==(1)== BY == ==
                                   ==(2)== BY ====
                                   ==(3)== BY == "-" ==.
           REPLACE ==(4)== BY == ==
                   ==(5)== BY == "-" ==.
           DISPLAY "<" AB(4)C ">".
           DISPLAY "<" AB(5)C ">".
           STOP RUN.
