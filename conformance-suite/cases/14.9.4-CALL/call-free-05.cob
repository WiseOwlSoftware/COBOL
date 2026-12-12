*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb132-call-byref-pointer
*> rules: [SR-14.9.4.3-10]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR10 (FORMAT 1): a BY REFERENCE (implied here - GR5's assumed mode) identifier-2
      *> shall be neither a strongly-typed group item nor a data item of class object or pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB" USING PT
           STOP RUN.
*>--- test
*> id: pb132-call-byref-strong-group
*> rules: [SR-14.9.4.3-10]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR10 (FORMAT 1): a strongly-typed group item shall not pass BY REFERENCE - a
      *> prototype-less callee cannot preserve the type discipline (kb/Work PB132).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          02 F1 PIC 9(4).
       01 V TYPE TPT.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB" USING V
           STOP RUN.
*>--- test
*> id: pb240-call-any-length-content-format2
*> rules: [SR-14.9.4.3-11]
*> portable: unverified
*>---
      *> kb/Work PB240 - ISO 14.9.4.3 SR18 (FORMAT 2): "Identifier-4 shall not
      *> be described with the ANY LENGTH clause." Identifier-4 is the BY
      *> CONTENT / BY VALUE operand of the program-prototype CALL, so the
      *> contained program's ANY LENGTH formal L may cross BY REFERENCE
      *> (14.8.2.3.2 rules d/e) but not BY CONTENT - COBOL1542.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB240NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB240NCI" AS NESTED USING X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB240NCI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING BY REFERENCE L.
       MAIN.
           CALL "PB240NCL" AS NESTED USING BY CONTENT L
           GOBACK.
       END PROGRAM PB240NCI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB240NCL COMMON.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M PIC X(6).
       PROCEDURE DIVISION USING BY REFERENCE M.
       MAIN.
           GOBACK.
       END PROGRAM PB240NCL.
       END PROGRAM PB240NC.
*>--- test
*> id: pb240-call-any-length-formal-mismatch
*> rules: [SR-14.9.4.3-11]
*> portable: unverified
*>---
      *> kb/Work PB240 - ISO 14.8.2.3.2 rule e), imported into a Format-2
      *> CALL by 14.9.4.3 SR25: "If the argument is described with the ANY
      *> LENGTH clause, the corresponding formal parameter shall be described
      *> with the ANY LENGTH clause." L (ANY LENGTH) crosses BY REFERENCE to
      *> a fixed PIC X(6) formal - COBOL1688. (The converse - a fixed
      *> argument meeting an ANY LENGTH formal - is rule d)'s legal case.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB240NM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB240NMI" AS NESTED USING X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB240NMI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING BY REFERENCE L.
       MAIN.
           CALL "PB240NML" AS NESTED USING BY REFERENCE L
           GOBACK.
       END PROGRAM PB240NMI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB240NML COMMON.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M PIC X(6).
       PROCEDURE DIVISION USING BY REFERENCE M.
       MAIN.
           GOBACK.
       END PROGRAM PB240NML.
       END PROGRAM PB240NM.
*>--- test
*> id: pb240-call-any-length-format1
*> rules: [SR-14.9.4.3-11]
*> portable: unverified
*>---
      *> kb/Work PB240 - ISO 14.9.4.3 SR11 (FORMAT 1): "Identifier-2 and
      *> identifier-3 shall not be described with the ANY LENGTH clause."
      *> The contained program forwards its own ANY LENGTH formal through a
      *> Format-1 CALL (no AS phrase) - COBOL1542, whatever the mode.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB240NF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB240NFI" AS NESTED USING X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB240NFI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING BY REFERENCE L.
       MAIN.
           CALL "PB240NFX" USING BY REFERENCE L
           GOBACK.
       END PROGRAM PB240NFI.
       END PROGRAM PB240NF.
*>--- test
*> id: pb132-call-vlg-argument
*> rules: [SR-14.9.4.3-12]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR12 (FORMAT 1): identifier-2 shall not reference a variable-length group
      *> (8.5.1.12.1 - a DYNAMIC LENGTH elementary item is subordinate to it). One predicate:
      *> ReferenceResolver.HasVariableLengthSubordinate (kb/Work PB132 reconciled the PB124 second copy).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB" USING G
           STOP RUN.
*>--- test
*> id: pb132-call-as-nested-in-function
*> rules: [SR-14.9.4.3-13]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR13: the NESTED phrase may be specified only in a program definition - a function
      *> definition contains no programs (kb/Work PB132; the old binder bound it clean).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB132F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-R PIC 9(4).
       PROCEDURE DIVISION RETURNING L-R.
       P.
           CALL "X" AS NESTED
           MOVE 1 TO L-R
           GOBACK.
       END FUNCTION PB132F.
*>--- test
*> id: pb132-call-as-nested-in-method
*> rules: [SR-14.9.4.3-13]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR13's OTHER context arm: a METHOD definition is not a program definition either
      *> (the function arm is pb132-call-as-nested-in-function; one predicate, both contexts).
       IDENTIFICATION DIVISION.
       CLASS-ID. CPB132M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CPB132M.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       P.
           CALL "X" AS NESTED
           GOBACK.
       END METHOD M1.
       END OBJECT.
       END CLASS CPB132M.
*>--- test
*> id: pb609-call-restricted-program-pointer-signature
*> rules: [SR-14.9.4.3-14]
*> portable: unverified
*>---
      *> kb/Work PB609. ISO 14.9.4.3 SR14: "If identifier-1 references a restricted program-pointer, the signature of
      *> the program-prototype specified in the definition of that pointer shall be the same as the signature of
      *> program-prototype-name-1." PP is restricted to PBT609A, whose one formal is PIC 9(4), and the CALL's AS phrase
      *> names PBT609C, whose formal is PIC X(4): the two signatures differ (8.13: a signature includes "the
      *> description of the parameters of the source unit, if any, and the manner of receiving parameters"), so the
      *> CALL is refused COBOL2936. The same-signature spelling is the positive golden
      *> 2002/pb609_call_restricted_program_pointer.
      *> Refused from 2014, where the rule is §2014:14.9.4.2 SR14 (kb/Work PB5714): COBOL-2002 states no such rule, only
      *> that "program-prototype-name-1, or the program prototype specified in the definition of identifier-1 if it is
      *> defined as a restricted program-pointer, is used to determine the characteristics of the called program"
      *> (§2002:14.8.4.3 GR7), so the same CALL compiles there (2002 witness:
      *> 14.8.4@2002-CALL-STATEMENT/g2002-call-restricted-pointer-as-other-prototype).
      *> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
      *> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
      *> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
      *> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609A IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBT609A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609C IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Z PIC X(4).
       PROCEDURE DIVISION USING L-Z.
       END PROGRAM PBT609C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB609N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PBT609A
           PROGRAM PBT609C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO PBT609A.
       01 PP TYPE PPT.
       01 WS-X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           SET PP TO ADDRESS OF PROGRAM PBT609A
           CALL PP AS PBT609C USING WS-X
           STOP RUN.
       END PROGRAM PB609N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609A.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           GOBACK.
       END PROGRAM PBT609A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Z PIC X(4).
       PROCEDURE DIVISION USING L-Z.
           GOBACK.
       END PROGRAM PBT609C.
*>--- test
*> id: pb609_call_restricted_program_pointer
*> rules: [SR-14.9.4.3-14]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB609 -- ISO 14.9.4.3 SR14, the CALL side of the restricted program-pointer.
      *> 13.18.60.4 GR25: "A restricted program-pointer shall contain only the predefined address NULL or the
      *> address of a program with the same signature as that identified by the specified program-prototype-name."
      *> 14.9.4.3 SR14 (Format 2, CALL identifier-1 AS program-prototype-name-1): "If identifier-1 references a
      *> restricted program-pointer, the signature of the program-prototype specified in the definition of that
      *> pointer shall be the same as the signature of program-prototype-name-1."
      *> PPT is restricted to PBT609A (one BY REFERENCE numeric PIC 9(4) formal). PBT609B has the same signature
      *> (its formal differs only in name), so `CALL PP AS PBT609B` is legal and 14.9.4.4 GR3 b) locates the program
      *> by the pointer's content -- PBT609A -- while 14.9.4.4 GR7 takes the characteristics from the prototype. The
      *> argument is checked against that signature (14.9.4.3 SR25 -> 14.8.2). A pointer restricted to one
      *> signature and a CALL naming another is the negative pb609-call-restricted-program-pointer-signature.
      *> EXPECTED OUTPUT: "A 0042" twice -- once through AS PBT609A and once through AS PBT609B, both reaching the
      *> program PP holds.
      *> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
      *> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
      *> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
      *> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609A IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBT609A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609B IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Y PIC 9(4).
       PROCEDURE DIVISION USING L-Y.
       END PROGRAM PBT609B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB609OK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PBT609A
           PROGRAM PBT609B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO PBT609A.
       01 PP TYPE PPT.
       01 WS-N PIC 9(4) VALUE 0042.
       PROCEDURE DIVISION.
       MAIN.
           SET PP TO ADDRESS OF PROGRAM PBT609A
           CALL PP AS PBT609A USING WS-N
           CALL PP AS PBT609B USING WS-N
           GOBACK.
       END PROGRAM PB609OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609A.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           DISPLAY "A " L-X
           GOBACK.
       END PROGRAM PBT609A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Y PIC 9(4).
       PROCEDURE DIVISION USING L-Y.
           DISPLAY "B " L-Y
           GOBACK.
       END PROGRAM PBT609B.
*>--- test
*> id: pb131-as-nested-identifier
*> rules: [SR-14.9.4.3-15]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR15 sentence 1: if the NESTED phrase is specified, literal-1 shall be specified.
      *> An identifier target cannot name a contained program at compile time (kb/Work PB131 pinned the
      *> long-enforced check; the diagnostic moved off the 0899 staging code to COBOL1676).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB131NI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NAME PIC X(8) VALUE "INNER".
       PROCEDURE DIVISION.
       MAIN.
           CALL W-NAME AS NESTED
           STOP RUN.
      *> a contained program exists, so only the identifier spelling is at fault
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER-P.
       PROCEDURE DIVISION.
       P.
           EXIT PROGRAM.
       END PROGRAM INNER-P.
       END PROGRAM PB131NI.
*>--- test
*> id: pb131-as-nested-scope
*> rules: [SR-14.9.4.3-15, GR-14.9.4.4-6]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR15 sentence 2: the AS NESTED literal shall name a program contained directly within
      *> the calling program, or a visible COMMON program. The old binder bound the NESTED flag, DISCARDED
      *> it, and let the runtime resolve any outermost program (kb/Work PB131) — the scope is now a bind-time
      *> check over the same 10.7.2 visibility the formal-mode lookup rides.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB131NG.
       PROCEDURE DIVISION.
       MAIN.
           CALL "NOWHERE" AS NESTED
           STOP RUN.
