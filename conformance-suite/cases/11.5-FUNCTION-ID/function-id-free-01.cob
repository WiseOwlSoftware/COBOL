*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb989_function_externalized_name_wins
*> rules: [GR-11.5.4-2, GR-12.3.8.4-11]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB989 - ISO 12.3.8.4 GR11 a), keyed by EXTERNALIZED name, with determination D-R3
      *> (docs/rearchitecture/DESIGN-external-repository.md 8.3): `FUNCTION PB989F` activates the function externalized
      *> "PB989F" even though a DIFFERENT function carries the user-function-name PB989F.
      *>
      *> DERIVATION. Two function definitions precede the caller: PB989F AS "PB989G" (user-function-name PB989F,
      *> externalized "PB989G") and PB989FX AS "PB989F" (user-function-name PB989FX, externalized "PB989F").
      *> GR11 NOTE 2: a specifier with no AS phrase has the function-prototype-name itself as its externalized name, so
      *> `FUNCTION PB989F` asks GR11 a) for a previous definition externalized "PB989F": PB989FX is it - PB989F + 200 = 201.
      *> 8.4.6.7 independently lets the word PB989F name PB989F AS "PB989G"; the standard does not rank the two clauses,
      *> and the externalized name wins (GnuCOBOL 3.2.0 resolves by externalized name only), with warning COBOL2969.
      *> `FUNCTION PB989H AS "PB989G"` is GR11 a) with literal-5 "PB989G": the definition PB989F AS "PB989G" - 1 + 100 = 101.
      *> Expected: F=0201 then H=0101.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB989F AS "PB989G".
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           COMPUTE L-R = L-X + 100.
           GOBACK.
       END FUNCTION PB989F.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB989FX AS "PB989F".
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           COMPUTE L-R = L-X + 200.
           GOBACK.
       END FUNCTION PB989FX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB989M2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB989F
           FUNCTION PB989H AS "PB989G".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 1.
       01 WS-R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE WS-R = FUNCTION PB989F(WS-N).
           DISPLAY "F=" WS-R.
           COMPUTE WS-R = FUNCTION PB989H(WS-N).
           DISPLAY "H=" WS-R.
           GOBACK.
       END PROGRAM PB989M2.
*>--- test
*> id: pb989_function_prototype_externalized_name
*> rules: [GR-11.5.4-2, GR-12.3.8.4-11]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB989 - ISO 12.3.8.4 GR11 + 11.5.4 GR2: a function PROTOTYPE named by a REPOSITORY entry activates the
      *> function whose EXTERNALIZED name is the prototype's literal-1, and a function DEFINITION that merely shares the
      *> prototype's WORD (and follows the caller) is not that function.
      *>
      *> DERIVATION. PB989W is a function prototype AS "PB989X" (11.5.4 GR2: literal-1 "is the name of the function
      *> prototype that is externalized to the operating environment"). The REPOSITORY entry `FUNCTION PB989W` names it
      *> (12.3.8.3 SR10, first alternative: "the name of a function prototype specified in this compilation group").
      *> GR11 a) takes the details from a function DEFINITION "specified previously in the same compilation group" whose
      *> externalized name is the prototype's: PB989X (below the prototype, above the caller) is one, and PB989W (the
      *> definition that FOLLOWS the caller, externalized "PB989W") is not previous and is not "PB989X" either. So the
      *> call activates PB989X: 7 * 3 = 21. The old order-blind table keyed prototype and definition by WORD, replaced the
      *> prototype with the following definition PB989W, and activated PB989W (7 * 5 = 35).
      *> The second entry names the externalized name directly: `FUNCTION PB989V AS "PB989X"` is GR11 a) with literal-5
      *> "PB989X" (NOTE 2), the same function: 21.
      *> Expected: W=0021 then V=0021.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB989W AS "PB989X" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       END FUNCTION PB989W.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB989X.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           COMPUTE L-R = L-X * 3.
           GOBACK.
       END FUNCTION PB989X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB989M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB989W
           FUNCTION PB989V AS "PB989X".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 7.
       01 WS-R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE WS-R = FUNCTION PB989W(WS-N).
           DISPLAY "W=" WS-R.
           COMPUTE WS-R = FUNCTION PB989V(WS-N).
           DISPLAY "V=" WS-R.
           STOP RUN.
       END PROGRAM PB989M1.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB989W.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           COMPUTE L-R = L-X * 5.
           GOBACK.
       END FUNCTION PB989W.
*>--- test
*> id: pb303_as_function_id_literal
*> rules: [SR-11.5.3-1]
*> portable: unverified
*>---
       *> kb/Work PB303 - the AS-phrase literal screen is ONE screen serving five
       *> clauses that state one rule.  Each paragraph gets its own negative so a
       *> regression that unwires ONE call site cannot hide behind the other four.
       *> ISO 11.5.3 syntax rule 1: "Literal-1 shall be an alphanumeric literal or a
       *> national literal and shall be neither a figurative constant nor a zero-length
       *> literal."  QUOTE is a figurative constant (ISO 8.3.3.6).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB303FQ AS QUOTE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  FN-R PIC 9(4).
       PROCEDURE DIVISION RETURNING FN-R.
       FN-P.
           MOVE 1 TO FN-R.
           GOBACK.
       END FUNCTION PB303FQ.
