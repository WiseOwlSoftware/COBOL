      *>--- conformance-case
      *> id: pb6608_pointer_call_outermost
      *> rules: [GR-13.18.60.4-24, GR-14.9.4.4-3, GR-8.4.3.13.4-2,
      *>    SR-8.4.6.3-1, SR-8.4.6.3-3, 2014-GR-13.18.60.3-23,
      *>    2002-GR-13.16.58.3-16, 2002-GR-8.4.2.12.3-2,
      *>    2014-GR-8.4.2.13.3-2, 2002-SR-8.4.5.2-1, 2014-SR-8.4.5.2-1,
      *>    2002-SR-8.4.5.2-3, 2014-SR-8.4.5.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.3 GR16: "For a COBOL program, the address is for
      *> an outermost program." §2002:8.4.2.12.3 GR2: "For a COBOL
      *> program, the address is that of the outermost program identified
      *> by the externalized program-name in its PROGRAM-ID paragraph."
      *> §2002:14.8.4.3 GR3: "If identifier-1 references a program-pointer
      *> data item, the data item referenced by identifier-1 contains the
      *> location of the program being called."
      *> So SET P TO ADDRESS OF PROGRAM "PB6608W" addresses the OUTERMOST
      *> PB6608W, and CALL P runs it, although PB6608M also contains a
      *> program named PB6608W (§2002:11.9.2 SR3 asks a contained name to
      *> be unique only among the programs of its own outermost program).
      *> A CALL "PB6608W" by NAME from PB6608M is located by its scope:
      *> §2002:8.4.5.2 SR1 lets the containing program reference its
      *> directly contained program, so that CALL runs the contained one.
      *> Fails if the pointer's held name is re-resolved through the
      *> caller's scope (the first line shows CONTAINED; kb/Work PB6608),
      *> or if the call by name skips the scope (the second shows
      *> OUTERMOST). The third line repeats the pointer call after the
      *> call by name, so a cached instance cannot stand in for either.
      *> §2023:13.18.60.4 GR24: P holds the address of the outermost
      *> program. Fails if the call through P reaches the contained one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6608M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF PROGRAM "PB6608W".
           CALL P.
           CALL "PB6608W".
           CALL P.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6608W.
       PROCEDURE DIVISION.
           DISPLAY "CONTAINED PB6608W".
           GOBACK.
       END PROGRAM PB6608W.
       END PROGRAM PB6608M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6608W.
       PROCEDURE DIVISION.
           DISPLAY "OUTERMOST PB6608W".
           GOBACK.
       END PROGRAM PB6608W.
