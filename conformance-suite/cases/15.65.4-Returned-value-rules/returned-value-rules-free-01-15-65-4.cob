*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb63_module_name_lengths
*> rules: [RV-15.65.4-1, RV-15.65.4-4, RV-15.65.4-5, RV-15.65.4-6, RV-15.65.4-9, DOC-A.1-135, DOC-A.1-136, DOC-A.1-137]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> PB63 - FUNCTION MODULE-NAME's returned value (15.65.4): r1 "an alphanumeric dynamic length elementary
      *> item with no trailing spaces, except that in a COBOL main program with the ACTIVATING keyword a
      *> single space is returned" - every LENGTH below equals its content (the sweep's RV-15.65.4-1 pin);
      *> r5 ACTIVATING names the element that activated the current one - "by a CALL statement, an INVOKE
      *> statement, a function reference" - so a plain program CALLed from a METHOD names the METHOD-ID
      *> (S-ACT=SHOW, RV-15.65.4-5); r6 (an activation from a NESTED program): WiseOwl COBOL returns the nested
      *> program's OWN name (CONFORMANCE.md A.1 item 137), and r9's STACK chain agrees entry for entry
      *> (X-ACT=INR and X-STK=EXT;INR;PB63MNMAIN; - RV-15.65.4-6); r10 TOP-LEVEL is the run-unit main
      *> (A.1 item 136 - the element RunMain started).
      *> M-*: the main (10 characters). ACTIVATING in the main is the single space (r5): length 1. STACK is
      *>   "PB63MNMAIN; " (r9 - CURRENT, then the final single-space entry): length 12.
      *> X-*: PB63MNEXT, a separately compiled program CALLed by the CONTAINED PB63MNINR.
      *> S-*: PB63MNSUB, a plain program CALLed from method SHOW of class PB63MNCLS (INVOKEd by the main).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB63MNMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB63MNCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-L PIC 9(3).
       PROCEDURE DIVISION.
           DISPLAY "M-CUR=[" FUNCTION MODULE-NAME(CURRENT) "] "
                   FUNCTION LENGTH(FUNCTION MODULE-NAME(CURRENT))
           DISPLAY "M-ACT=[" FUNCTION MODULE-NAME(ACTIVATING) "] "
                   FUNCTION LENGTH(FUNCTION MODULE-NAME(ACTIVATING))
           DISPLAY "M-TOP=[" FUNCTION MODULE-NAME(TOP-LEVEL) "] "
                   FUNCTION LENGTH(FUNCTION MODULE-NAME(TOP-LEVEL))
           DISPLAY "M-STK=[" FUNCTION MODULE-NAME(STACK) "] "
                   FUNCTION LENGTH(FUNCTION MODULE-NAME(STACK))
           CALL "PB63MNINR"
           INVOKE PB63MNCLS "SHOW"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB63MNINR.
       PROCEDURE DIVISION.
           CALL "PB63MNEXT"
           GOBACK.
       END PROGRAM PB63MNINR.
       END PROGRAM PB63MNMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB63MNEXT.
       PROCEDURE DIVISION.
           DISPLAY "X-CUR=[" FUNCTION MODULE-NAME(CURRENT) "]"
           DISPLAY "X-ACT=[" FUNCTION MODULE-NAME(ACTIVATING) "] "
                   FUNCTION LENGTH(FUNCTION MODULE-NAME(ACTIVATING))
           DISPLAY "X-STK=[" FUNCTION MODULE-NAME(STACK) "]"
           DISPLAY "X-TOP=[" FUNCTION MODULE-NAME(TOP-LEVEL) "]"
           GOBACK.
       END PROGRAM PB63MNEXT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB63MNSUB.
       PROCEDURE DIVISION.
           DISPLAY "S-CUR=[" FUNCTION MODULE-NAME(CURRENT) "]"
           DISPLAY "S-ACT=[" FUNCTION MODULE-NAME(ACTIVATING) "] "
                   FUNCTION LENGTH(FUNCTION MODULE-NAME(ACTIVATING))
           DISPLAY "S-STK=[" FUNCTION MODULE-NAME(STACK) "]"
           GOBACK.
       END PROGRAM PB63MNSUB.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB63MNCLS.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "C-CUR=[" FUNCTION MODULE-NAME(CURRENT) "]"
           DISPLAY "C-ACT=[" FUNCTION MODULE-NAME(ACTIVATING) "]"
           CALL "PB63MNSUB"
           GOBACK.
       END METHOD SHOW.
       END FACTORY.
       END CLASS PB63MNCLS.
*>--- test
*> id: module_name
*> rules: [RV-15.65.4-7, RV-15.65.4-8]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:15.65 FUNCTION MODULE-NAME — the running COBOL hierarchy. CURRENT (r7) = the outermost program of
      *> the running compilation unit; ACTIVATING (r5) = the activator, a single space in the main program;
      *> TOP-LEVEL (r10) = the run-unit main; NESTED (r8) = the most-recently-nested running program;
      *> STACK (r9) = CURRENT;<activators>;TOP-LEVEL;<space>. MAINMOD is the main; it CALLs NESTPROG (contained)
      *> and SUBMOD (separate).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINMOD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(20).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION MODULE-NAME(CURRENT)    TO WS-NAME.
           DISPLAY "M-CUR=[" WS-NAME "]".
           MOVE FUNCTION MODULE-NAME(ACTIVATING) TO WS-NAME.
           DISPLAY "M-ACT=[" WS-NAME "]".
           MOVE FUNCTION MODULE-NAME(TOP-LEVEL)  TO WS-NAME.
           DISPLAY "M-TOP=[" WS-NAME "]".
           CALL "NESTPROG".
           CALL "SUBMOD".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NESTPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(20).
       PROCEDURE DIVISION.
       NP.
           MOVE FUNCTION MODULE-NAME(CURRENT)    TO WS-NAME.
           DISPLAY "N-CUR=[" WS-NAME "]".
           MOVE FUNCTION MODULE-NAME(NESTED)     TO WS-NAME.
           DISPLAY "N-NST=[" WS-NAME "]".
           MOVE FUNCTION MODULE-NAME(ACTIVATING) TO WS-NAME.
           DISPLAY "N-ACT=[" WS-NAME "]".
           EXIT PROGRAM.
       END PROGRAM NESTPROG.
       END PROGRAM MAINMOD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBMOD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STK  PIC X(40).
       PROCEDURE DIVISION.
       SM.
           MOVE FUNCTION MODULE-NAME(ACTIVATING) TO WS-STK.
           DISPLAY "S-ACT=[" WS-STK "]".
           MOVE FUNCTION MODULE-NAME(STACK)      TO WS-STK.
           DISPLAY "S-STK=[" WS-STK "]".
           EXIT PROGRAM.
       END PROGRAM SUBMOD.
