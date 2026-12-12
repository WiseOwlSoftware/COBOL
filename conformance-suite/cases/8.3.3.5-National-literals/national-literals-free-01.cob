*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3245-national-literal-unterminated-free
*> rules: [FMT-8.3.3.5.2]
*> portable: unverified
*>---
*> kb/Work PB3245 - ISO 8.3.3.5.2 prints a national literal between an
*> opening and a closing quotation symbol, and 6.4.2: "When such a literal
*> is incomplete at the end of a line, the incomplete portion of the
*> literal shall be terminated by a floating continuation indicator". The
*> VALUE literal below ends its line open with no indicator, so it is
*> refused, named by COBOL5563 (it was COBOL0001 at the opening delimiter).
*>   cite.py --check 6.4.2 "When such a literal is incomplete at the end
*>     of a line" -> OK
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3245NAT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC N(4) VALUE N"AB.
PROCEDURE DIVISION.
    DISPLAY X.
    STOP RUN.
*>--- test
*> id: pb1136_invoke_selector_forms
*> rules: [GR-8.3.3.5.4-4, SR-14.9.23.3-2, SR-14.9.23.3-7, SR-14.9.23.3-8]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.23 — the INVOKE method SELECTOR in every class the standard admits (kb/Work PB1136).
      *>   SR2: "Literal-1 shall be of class alphanumeric or national and shall not be a zero-length literal."
      *>   SR8: "Identifier-2 shall reference an alphanumeric or national data item."
      *>   GR2 a): literal-1 or the content of identifier-2 "is the name of the method to be invoked as described in
      *>   8.3.2.2, User-defined words" — so every selector below names the method GREET or GETNAME.
      *> Every expected line is DERIVED from the standard, not captured:
      *>   1 HI        identifier-2 of category NATIONAL (PIC N(5) VALUE N"GREET") through the universal U — SR8's
      *>               national half (it was refused "a later refinement").
      *>   2 HI        identifier-2 a NATIONAL GROUP (GROUP-USAGE NATIONAL is class and category national,
      *>               §2023:13.18.29.4 GR2b) holding "GREET".
      *>   3 HI        literal-1 hexadecimal-NATIONAL: §2023:8.3.3.5.4 GR4 gives one national character per
      *>               hex-character-sequence (four digits here, D-N1), so NX"00470052004500450054" is GREET — the
      *>               method-name decoder read it as alphanumeric hex (" G R E E T") and refused it.
      *>   4 ACCOUNT   the same NX literal-1 as the INLINE form's method name (§2023:8.4.3.4.3 SR3 holds it to
      *>               §2023:14.9.23's syntax rules), NX"004700450054004E0041004D0045" = GETNAME; the PIC X(8) result
      *>               "ACCOUNT " is DISPLAYed whole.
      *>   5 ACCOUNT   an alphanumeric concatenation expression as the INLINE method name: §2023:8.8.3.3 GR3 — it "may
      *>               be used anywhere a literal of that class may be used" ("GET" & "NAME" = GETNAME).
      *>   6 HI        a concatenation as the INVOKE statement's literal-1 ("GR" & "EET"), the twin of 5.
      *>   7 HI        identifier-2 an ALPHANUMERIC GROUP ("class and category alphanumeric", §2023:8.5.2.1) holding
      *>               "GREET" - its content is the group's character positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1136SF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1136C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O  USAGE OBJECT REFERENCE PB1136C.
       01 U  USAGE OBJECT REFERENCE.
       01 MN PIC N(5) VALUE N"GREET".
       01 MG GROUP-USAGE NATIONAL.
          05 MG1 PIC N(3) VALUE N"GRE".
          05 MG2 PIC N(2) VALUE N"ET".
       01 MA.
          05 MA1 PIC X(2) VALUE "GR".
          05 MA2 PIC X(3) VALUE "EET".
       01 W  PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1136C "NEW" RETURNING O.
           SET U TO O.
           DISPLAY "1=" WITH NO ADVANCING.
           INVOKE U MN.
           DISPLAY "2=" WITH NO ADVANCING.
           INVOKE U MG.
           DISPLAY "3=" WITH NO ADVANCING.
           INVOKE O NX"00470052004500450054".
           MOVE O :: NX"004700450054004E0041004D0045" TO W.
           DISPLAY "4=" W.
           MOVE O :: "GET" & "NAME" TO W.
           DISPLAY "5=" W.
           DISPLAY "6=" WITH NO ADVANCING.
           INVOKE O "GR" & "EET".
           DISPLAY "7=" WITH NO ADVANCING.
           INVOKE U MA.
           GOBACK.
       END PROGRAM PB1136SF.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1136C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "HI".
       END METHOD GREET.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NAME PIC X(8).
       PROCEDURE DIVISION RETURNING LK-NAME.
       MAIN.
           MOVE "ACCOUNT" TO LK-NAME.
       END METHOD GETNAME.
       END OBJECT.
       END CLASS PB1136C.
*>--- test
*> id: r03-hex-national-literal-at-85
*> rules: [GR-8.3.3.5.4-5]
*> portable: unverified
*>---
      *> The hexadecimal-national literal NX"..." is ISO 8.3.3.5.2 Format 2 of a
      *> NATIONAL literal, and national data is a COBOL-2002 introduction - so it
      *> must be rejected at COBOL-85 exactly as N"..." is (fix-queue R03).
      *>
      *> THIS IS THE HALF A NEW TOKEN WOULD HAVE BROKEN. The fix folds Format 2
      *> into the existing NATLIT token, because 8.3.3.5.4 GR2 is an ALL-FORMATS
      *> rule ("National literals are of the class and category national"). One
      *> consequence is that the 2002 introduction gate keeps firing with no edit
      *> at all - the pass keys on the token, and Format 2 IS that token.
      *> A separate NATHEXLIT token would have entered the gate's blind spot and
      *> compiled clean at COBOL-85 (feedback_edition_gate_sweep).
      *>
      *> Note there is no national PICTURE anywhere in this program: the gate
      *> being proven is the LITERAL's, not the data item's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R03HEX85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LENGTH(NX"00410042") TO L.
           DISPLAY "L=" L.
           STOP RUN.
