*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4611-entry-convention-cobol-below-2014
*> rules: [FMT-11.9.7.2]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:11.9.7.2: ENTRY-CONVENTION IS { COBOL | entry-convention-name-1 }, and §2023:11.9.7.4 GR2:
      *> "When COBOL is specified, the naming convention and mapping of method-names and program-names are as
      *> specified in 8.3.2.2". The COBOL ALTERNATIVE is a COBOL-2014 addition: the 2014 FCD format lists it
      *> (t2014.txt:13144-13146) and ISO/IEC 1989:2002 (11.8.5) has only ENTRY-CONVENTION IS entry-convention-name-1.
      *> So this program, the clause with the COBOL alternative, is refused below 2014 (COBOL0900) and accepted
      *> from 2014 (pb232_entry_convention_cobol). The CLAUSE itself is a 2002 clause: a named convention draws
      *> no edition diagnostic at 2002, only the implementor's COBOL2385 (pb232-entry-convention-name; kb/Work
      *> PB4611 - the whole clause used to be gated at 2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4611N1.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb232-entry-convention-name
*> rules: [GR-11.9.7.4-3, GR-14.9.4.4-10, DOC-A.1-64]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:11.9.7.4 GR3: "When entry-convention-name-1 is specified, the meaning of the entry
      *> convention is implementor-defined." WiseOwl COBOL defines no entry-convention-name (docs/CONFORMANCE.md
      *> §7, Annex A.1 item 64); the one convention provided is COBOL. A named convention is refused by name
      *> (COBOL2385) instead of being silently activated with the COBOL convention (kb/Work PB232) - which
      *> is what happened before: the clause was parsed and read by nothing but the edition gate. The clause with
      *> an entry-convention-name is in ISO/IEC 1989:2002 too (11.8.5: ENTRY-CONVENTION IS entry-convention-name-1,
      *> GR2: its meaning is implementor-defined); only the COBOL alternative is a 2014 addition, so 2002 draws
      *> COBOL2385 alone, with no edition diagnostic beside it (kb/Work PB4611).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W56ECNEG.
       OPTIONS.
           ENTRY-CONVENTION IS STDCALL.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHED"
           STOP RUN.
*>--- test
*> id: pb232-entry-convention-contained
*> rules: [SR-11.9.7.3-1]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:11.9.7.3 SR1: "The ENTRY-CONVENTION clause may be specified only in a class
      *> definition, a function definition, a function-prototype definition, an interface definition, a program
      *> prototype definition, or a program definition that is not contained within another program." Here it
      *> is written in a CONTAINED program, even with the one convention provided (COBOL), so the placement rule
      *> alone refuses it: COBOL2385 (kb/Work PB232). Below 2014 the COBOL alternative is itself a later edition's (COBOL0900, kb/Work PB4611).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W56ECCN.
       PROCEDURE DIVISION.
           CALL "W56ECCI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W56ECCI.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHED"
           GOBACK.
       END PROGRAM W56ECCI.
       END PROGRAM W56ECCN.
*>--- test
*> id: pb232_entry_convention_cobol
*> rules: [SR-11.9.7.3-1, GR-11.9.7.4-1, GR-11.9.7.4-2, GR-14.9.4.4-10, FMT-11.9.7.2, DOC-A.1-64]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:11.9.7 ENTRY-CONVENTION clause (kb/Work PB232) - the POSITIVE control.
      *> §2023:11.9.7.2: ENTRY-CONVENTION IS { COBOL | entry-convention-name-1 }. §2023:11.9.7.3 SR1 permits the clause
      *> in "a program definition that is not contained within another program" - this outermost program.
      *> §2023:11.9.7.4 GR2: "When COBOL is specified, the naming convention and mapping of method-names and
      *> program-names are as specified in 8.3.2.2" - so the CALL of the contained program by its name in a
      *> different case ("w56ecin") activates it (§2023:8.3.2.2: lowercase and uppercase letters are equivalent).
      *> The contained program carries no ENTRY-CONVENTION (SR1 forbids it there) and is COBOL by GR4 c.
      *> Expected, derived from the rules: the clause is accepted; OUTER then INNER then OUTER-END.
      *> Fails if: COBOL is refused as a convention name (COBOL2385 over-reach), or the case-insensitive
      *> name mapping of GR2 / §2023:8.3.2.2 does not locate the contained program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W56ECOUT.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       PROCEDURE DIVISION.
           DISPLAY "OUTER"
           CALL "w56ecin"
           DISPLAY "OUTER-END"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W56ECIN.
       PROCEDURE DIVISION.
           DISPLAY "INNER"
           GOBACK.
       END PROGRAM W56ECIN.
       END PROGRAM W56ECOUT.
