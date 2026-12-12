      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb988-function-definition-85
      *> rules: [FMT-10.7.2]
      *> portable: unverified
      *>---
      *> kb/Work PB988 (row FMT-10.7.2) - the END FUNCTION alternative of
      *> ISO/IEC 1989:2023 section 10.7.2 ends a function definition, whose
      *> FUNCTION-ID paragraph (section 11.5) is a COBOL-2002 introduction;
      *> COBOL-85 has neither, so the gate names the edition.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB988FD.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9.
       PROCEDURE DIVISION.
       FMAIN.
           EXIT PROGRAM.
       END FUNCTION PB988FD.
      *>--- test
      *> id: l1c08_end_marker_closes_unit
      *> rules: [GR-10.7.4-1]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:10.7.4 GR1 — each END PROGRAM marker ends ITS source unit
      *> GR1: "An end marker indicates the end of the specified source
      *>   unit."
      *> cite.py:
      *>   OK  §2023:10.7.4 GR1  (General rule)
      *>   OK  §2023:8.4.6.3 SR1  (Scope of program-names) "If the
      *>       program-name is that of a program that does not possess
      *>       the common attribute and that is directly contained
      *>       within another program, that program-name may be
      *>       referenced only by statements included in that
      *>       containing program"
      *> Layout: L1C08C directly contains L1C08D, whose unit is ended by
      *> END PROGRAM L1C08D, and then L1C08E, ended by END PROGRAM
      *> L1C08E; END PROGRAM L1C08C ends the outer unit and L1C08F
      *> follows as a separate program of the same compilation group.
      *> Each program declares its own X (no GLOBAL), so each DISPLAY
      *> of X shows which unit the statement belongs to.
      *> DERIVATION OF EVERY EXPECTED LINE:
      *> D X=DDDD   C calls D (directly contained, 8.4.6.3 1)); D's
      *>            reference to X is to D's own X.
      *> E X=EEEE   END PROGRAM L1C08D ended D (GR1), so E is NOT
      *>            contained in D but directly contained in C; C's CALL
      *>            of E is therefore legal and runs E, whose X is E's.
      *> F X=FFFF   END PROGRAM L1C08C ended C (GR1), so F is a separate
      *>            program, callable by C, with its own X.
      *> C X=OUTER  back in C after the calls: C's own X is untouched.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C08C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
       C-MAIN.
           CALL "L1C08D".
           CALL "L1C08E".
           CALL "L1C08F".
           DISPLAY "C X=" X.
           EXIT PROGRAM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C08D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "DDDD".
       PROCEDURE DIVISION.
       D-MAIN.
           DISPLAY "D X=" X.
           EXIT PROGRAM.
       END PROGRAM L1C08D.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C08E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "EEEE".
       PROCEDURE DIVISION.
       E-MAIN.
           DISPLAY "E X=" X.
           EXIT PROGRAM.
       END PROGRAM L1C08E.
       END PROGRAM L1C08C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C08F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "FFFF".
       PROCEDURE DIVISION.
       F-MAIN.
           DISPLAY "F X=" X.
           EXIT PROGRAM.
       END PROGRAM L1C08F.
      *>--- test
      *> id: pb988-end-program-missing-container
      *> rules: [SR-10.7.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB988 - ISO/IEC 1989:2023 section 10.7.3 SR1:
      *>   "An end marker shall be present in every source unit that
      *>   contains, is contained in, or precedes another source unit."
      *>   cite.py: OK  10.7.3 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988C.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB988CN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988CN.
       PROCEDURE DIVISION.
       NMAIN.
           DISPLAY "NESTED".
           EXIT PROGRAM.
       END PROGRAM PB988CN.
      *>--- test
      *> id: pb988-end-program-missing-precedes
      *> rules: [SR-10.7.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB988 - ISO/IEC 1989:2023 section 10.7.3 SR1:
      *>   "An end marker shall be present in every source unit that
      *>   contains, is contained in, or precedes another source unit."
      *>   cite.py: OK  10.7.3 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988D.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FIRST".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988DS.
       PROCEDURE DIVISION.
       SMAIN.
           DISPLAY "SECOND".
           EXIT PROGRAM.
      *>--- test
      *> id: pb988-end-program-name-mismatch
      *> rules: [SR-10.7.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB988 - ISO/IEC 1989:2023 section 10.7.3 SR2:
      *>   "Program-name-1 shall be identical to the program-name
      *>   declared in a preceding PROGRAM-ID paragraph."
      *>   cite.py: OK  10.7.3 2)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988A.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "RAN".
           STOP RUN.
       END PROGRAM PB988Z.
      *>--- test
      *> id: pb988-end-program-order-reversed
      *> rules: [SR-10.7.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB988 - ISO/IEC 1989:2023 section 10.7.3 SR3:
      *>   "If a PROGRAM-ID paragraph declaring a specific program-name
      *>   is stated between the PROGRAM-ID paragraph and the END
      *>   PROGRAM marker for program-name-1, then an END PROGRAM
      *>   marker referencing program-name shall precede the END
      *>   PROGRAM marker referencing program-name-1."
      *>   cite.py: OK  10.7.3 3)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988B.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB988BN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988BN.
       PROCEDURE DIVISION.
       NMAIN.
           DISPLAY "NESTED".
           EXIT PROGRAM.
       END PROGRAM PB988B.
       END PROGRAM PB988BN.
      *>--- test
      *> id: pb988-end-method-interface-mismatch
      *> rules: [SR-10.7.3-5]
      *> portable: unverified
      *>---
      *> kb/Work PB988 - ISO/IEC 1989:2023 section 10.7.3 SR5:
      *>   "Method-name-1 shall be identical to the method-name
      *>   declared in the corresponding METHOD-ID paragraph."
      *>   cite.py: OK  10.7.3 5)
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB988I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PONG.
       END INTERFACE PB988I.
      *>--- test
      *> id: pb988-end-method-names-property-method
      *> rules: [SR-10.7.3-5]
      *> portable: unverified
      *>---
      *> kb/Work PB988 - ISO/IEC 1989:2023 section 10.7.3 SR5:
      *>   "If the PROPERTY phrase is specified in the METHOD-ID
      *>   paragraph, method-name-1 shall be omitted."
      *>   cite.py: OK  10.7.3 5)
       IDENTIFICATION DIVISION.
       CLASS-ID. PB988K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-V PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY V.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9.
       PROCEDURE DIVISION RETURNING LK-V.
       GMAIN.
           MOVE W-V TO LK-V.
       END METHOD V.
       END OBJECT.
       END CLASS PB988K.
      *>--- test
      *> id: pb988-end-function-name-mismatch
      *> rules: [SR-10.7.3-7]
      *> portable: unverified
      *>---
      *> kb/Work PB988 - ISO/IEC 1989:2023 section 10.7.3 SR7:
      *>   "User-function-name-1 shall be identical to the
      *>   user-function-name declared in the corresponding FUNCTION-ID
      *>   paragraph."
      *>   cite.py: OK  10.7.3 7)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB988F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9.
       PROCEDURE DIVISION RETURNING LK-R.
       FMAIN.
           MOVE 7 TO LK-R.
           GOBACK.
       END FUNCTION PB988G.
      *>--- test
      *> id: pb988-end-program-prototype-name-mismatch
      *> rules: [SR-10.7.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB988 - ISO/IEC 1989:2023 section 10.7.3 SR8:
      *>   "Program-prototype-name-1 shall be identical to the
      *>   program-prototype-name declared in the corresponding
      *>   PROGRAM-ID paragraph."
      *>   cite.py: OK  10.7.3 8)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB988P IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM PB988Q.
      *>--- test
      *> id: pb988-end-function-prototype-name-mismatch
      *> rules: [SR-10.7.3-9]
      *> portable: unverified
      *>---
      *> kb/Work PB988 - ISO/IEC 1989:2023 section 10.7.3 SR9:
      *>   "Function-prototype-name-1 shall be identical to the
      *>   function-prototype-name declared in the corresponding
      *>   FUNCTION-ID paragraph."
      *>   cite.py: OK  10.7.3 9)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB988FP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9.
       PROCEDURE DIVISION RETURNING LK-R.
       END FUNCTION PB988FQ.
