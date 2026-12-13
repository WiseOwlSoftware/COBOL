      *>--- conformance-case
      *> id: pb7033_scope_of_names_85
      *> rules: [1985-SR-X.1.3.8-2, 1985-SR-X.1.3.8-3, 1985-SR-X.1.3.8-p2,
      *>     1985-GR-X.1.3.8-L5.1, 1985-SR-X.1.3.8-L4.3, 1985-SR-X.1.3.8.2-p1,
      *>     1985-SR-X.1.3.3-p3, 1985-GR-X.1.3.3-p6, 1985-SR-X.2.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.1.3.8 p2: paragraph-names and section-names "may be
      *> referenced only by statements and entries in that program in
      *> which the user-defined word is declared". So the containing
      *> program and the contained program each declare section SEC-1
      *> and paragraph PAR-1, and each program's PERFORM reaches its
      *> own.
      *> §1985:X.1.3.8 p5: a condition-name declared in the
      *> Configuration Section "may be referenced only by statements
      *> and entries either in that program which contains a
      *> Configuration Section or in any program contained within that
      *> program": the contained program tests SW-ON and SW-OFF, which
      *> only the containing program declares (the rule
      *> 1985-SR-X.1.3.8-L4.3, the third word of that list).
      *> A condition-name declared in a data description entry is of
      *> the last list of §1985:X.1.3.8 (rule 1985-GR-X.1.3.8-L5.1),
      *> whose conventions are those of §1985:X.1.3.8.2: FLG-ON is
      *> declared in both programs, under a different FLG each, and
      *> each program's IF reads the condition-name of its own program.
      *> §1985:X.1.3.8.2 p1: a data-name "may be referenced only by
      *> that program except when one or more of the names is global
      *> and the program contains other programs": the contained
      *> program names GD, declared GLOBAL in the container, and
      *> declares its own LD, so the same user-defined word LD means a
      *> different item in each program.
      *> §1985:X.1.3.3 p3: "A local name, however, may be used only to
      *> refer to the object with which it is associated from within
      *> the program in which the local name is declared", and p6: "If
      *> a data-name, a file-name, or a condition-name declared in a
      *> data description entry is not global, the name is local": LD
      *> is not global, so each LD is read only in the program that
      *> declares it. §1985:X.2.2 p1: both programs group their
      *> entries into the Identification, Environment, Data and
      *> Procedure Divisions in that order, each beginning with its
      *> division header.
      *> Each leg fails if a PERFORM or reference resolves to the other
      *> program's declaration, or if SW-ON / SW-OFF / GD is refused in
      *> the contained program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 ON STATUS IS SW-ON OFF STATUS IS SW-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LD          PIC X(5) VALUE "OUTER".
       01  GD GLOBAL   PIC X(5) VALUE "GLOBL".
       01  FLG         PIC X VALUE "Y".
           88  FLG-ON  VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PAR.
           PERFORM SEC-1.
           PERFORM PAR-1.
           CALL "PB7033B".
           IF FLG-ON
               DISPLAY "A COND ON"
           END-IF.
           DISPLAY "A AFTER " LD.
           STOP RUN.
       SEC-1 SECTION.
       SEC-1-PAR.
           DISPLAY "A SEC-1 " LD.
       PAR-1-SEC SECTION.
       PAR-1.
           DISPLAY "A PAR-1 " GD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LD          PIC X(5) VALUE "INNER".
       01  FLG         PIC X VALUE "N".
           88  FLG-ON  VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PAR.
           PERFORM SEC-1.
           PERFORM PAR-1.
           IF SW-ON OR SW-OFF
               DISPLAY "B SWITCH NAMES SEEN"
           END-IF.
           IF FLG-ON
               DISPLAY "B COND ON"
           ELSE
               DISPLAY "B COND OFF"
           END-IF.
           EXIT PROGRAM.
       SEC-1 SECTION.
       SEC-1-PAR.
           DISPLAY "B SEC-1 " LD.
       PAR-1-SEC SECTION.
       PAR-1.
           DISPLAY "B PAR-1 " GD.
       END PROGRAM PB7033B.
       END PROGRAM PB7033A.
