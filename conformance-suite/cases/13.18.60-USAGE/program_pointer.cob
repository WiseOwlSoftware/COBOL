      *>--- conformance-case
      *> id: program_pointer
      *> rules: [SR-13.18.60.3-8, GR-13.18.60.4-24, SR-14.9.4.3-1,
      *>    SR-14.9.39.3-21, GR-14.9.39.4-16, DOC-A.1-217,
      *>    2002-GR-14.8.35.3-13, 2014-SR-14.9.35.2-21,
      *>    2014-DOC-A.1-199, 2014-SR-8.8.4.1.1-10,
      *>    2014-GR-13.18.60.3-23, 2014-SR-13.18.60.2-8,
      *>    2014-SR-14.9.4.2-1, 2014-GR-8.5.2.13-p1,
      *>    2014-GR-8.4.2.10-p1, 2014-GR-8.8.4.1.1.12-p1,
      *>    2014-GR-14.9.35.3-16, 2002-GR-8.5.2.12-p1,
      *>    2002-SR-8.8.4.1.1-10, 2002-SR-13.16.58.2-7, GR-8.8.4.2.1-11, GR-8.6.4-p2,
      *>    2002-GR-8.6.3-p2, 2014-GR-8.6.3-p2, 2002-GR-13.16.58.3-16,
      *>    2002-SR-14.8.4.2-1, 2002-GR-8.4.2.10-p1, GR-8.5.2.15-p1,
      *>    GR-14.6.13.1.6-T13.101, 2014-GR-14.6.12.1.5-T14.76,
      *>    2002-GR-14.5.12.1.5-T14.65]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR16 is the same rule in 2023. Fails if the
      *> SET statement calls the program or if the address cannot be
      *> used in a CALL statement.
      *> USAGE PROGRAM-POINTER (2002): a data item that may contain the
      *> address of a program (for a COBOL program, "the address is that
      *> of the outermost program identified by the externalized
      *> program-name in its PROGRAM-ID paragraph", §2002:8.4.2.12.3
      *> GR2). Covers: the initial NULL state ("data items of class
      *> object and class pointer are initialized to null",
      *> §2002:13.16.61.3 GR4); SET format 8 (§2002:14.8.35) with the
      *> §2002:8.4.2.12 program-address-identifier sender - ADDRESS OF
      *> PROGRAM literal and identifier (GR1a, GR1b) - a program-pointer
      *> sender, and NULL; pointer relations (= / NOT = / NULL); CALL
      *> through the pointer (§2002:14.8.4.2 SR1: "Identifier-1 shall be
      *> defined as an alphanumeric, national, or program-pointer data
      *> item"); and the not-found leg: "If the runtime system cannot
      *> locate the program, the EC-PROGRAM-NOT-FOUND exception
      *> condition is set to exist and the value of the
      *> address-identifier is the predefined address NULL"
      *> (§2002:8.4.2.12.3 GR4). EC-PROGRAM-NOT-FOUND is fatal; its
      *> checking is on, so the declarative runs (§2002:14.5.12.1.2 GR2)
      *> and RESUME AT NEXT STATEMENT continues at the IF, where PP-1 is
      *> NULL whether or not the interrupted SET stored the NULL sender
      *> (PP-1 was set to NULL just before).
       >>TURN EC-PROGRAM-NOT-FOUND CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPMAINP10PT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP-1 USAGE PROGRAM-POINTER.
       01 PP-2 USAGE PROGRAM-POINTER.
       01 W-NAME PIC X(10) VALUE "PPSUBP10PT".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-NF SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-NOT-FOUND.
       D-NF-P.
           DISPLAY "NF-RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN.
           IF PP-1 = NULL DISPLAY "INIT-NULL" END-IF.
           SET PP-1 TO ADDRESS OF PROGRAM "PPSUBP10PT".
           IF PP-1 NOT = NULL DISPLAY "SET-LIT" END-IF.
           CALL PP-1.
           SET PP-2 TO ADDRESS OF PROGRAM W-NAME.
           IF PP-1 = PP-2 DISPLAY "SAME" END-IF.
           SET PP-2 TO PP-1.
           IF PP-2 NOT = NULL DISPLAY "COPIED" END-IF.
           CALL PP-2.
           SET PP-1 TO NULL.
           IF PP-1 = NULL DISPLAY "NULLED" END-IF.
           SET PP-1 TO ADDRESS OF PROGRAM "NOSUCHPROG".
           IF PP-1 = NULL DISPLAY "NOTFOUND-NULL" END-IF.
           STOP RUN.
       END PROGRAM PPMAINP10PT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPSUBP10PT.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SUB-CALLED".
           GOBACK.
       END PROGRAM PPSUBP10PT.
