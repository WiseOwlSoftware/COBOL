*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb132-call-target-category
*> rules: [SR-14.9.4.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR1: identifier-1 shall be defined as an alphanumeric, national, or program-pointer
      *> data item. A numeric target fell through to a garbage name-string read at RUN time (kb/Work PB132).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N9 PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           CALL N9
           STOP RUN.
*>--- test
*> id: pb132_dynamic_call_target
*> rules: [SR-14.9.4.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB132 - ISO 14.9.4.3 SR1's LEGAL side + 14.9.4.4 GR3b: identifier-1 is an alphanumeric
      *> data item and the activated program is the one whose name is its VALUE at execution time. The
      *> COBOL1681 screen must admit this (its job is the numeric/boolean/index targets only).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132DY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-PGM PIC X(8) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "PB132DS" TO W-PGM
           CALL W-PGM
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132DS.
       PROCEDURE DIVISION.
       P.
           DISPLAY "DYN=OK"
           GOBACK.
       END PROGRAM PB132DS.
       END PROGRAM PB132DY.
*>--- test
*> id: pb3355-call-target-alphanumeric-edited
*> rules: [SR-14.9.4.3-1]
*> portable: unverified
*>---
      *> kb/Work PB3355 - ISO 14.9.4.3 SR1: "Identifier-1 shall be defined as an alphanumeric, national, or
      *> program-pointer data item" (cite.py --check 14.9.4.3 "Identifier-1 shall be defined as an alphanumeric,
      *> national, or program-pointer data item" -> OK). 8.5.2.1: "Use of the name of a data class or data category in
      *> the rules of COBOL refers to the category unless class is specifically indicated" (cite.py --check -> OK), and
      *> SR1 names no class, so the rule admits the CATEGORY alphanumeric; Table 2 lists alphanumeric-edited as a
      *> category of its own (class alphanumeric, category alphanumeric-edited). W-EDITED is of category
      *> alphanumeric-edited and is refused (COBOL1681), exactly as ASSIGN USING (12.4.5.2 SR7: "Data-name-1 shall
      *> reference an alphanumeric data item") and the record keys refuse it (kb/Work PB850).
      *> Why this can fail: the screen asked the class lattice, where alphanumeric-edited answers class alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3355CALL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-EDITED PIC XXBXXXXX VALUE "PB 355SB".
       PROCEDURE DIVISION.
       MAIN.
           CALL W-EDITED
           STOP RUN.
*>--- test
*> id: pb3355-call-target-strong-group
*> rules: [SR-14.9.4.3-1]
*> portable: unverified
*>---
      *> kb/Work PB3355 - ISO 14.9.4.3 SR1: "Identifier-1 shall be defined as an alphanumeric, national, or
      *> program-pointer data item" (cite.py --check 14.9.4.3 "Identifier-1 shall be defined as an alphanumeric,
      *> national, or program-pointer data item" -> OK). The rule names a CATEGORY (8.5.2.1: "Use of the name of a
      *> data class or data category in the rules of COBOL refers to the category unless class is specifically
      *> indicated" -> OK) and "Both the class and the category of a strongly-typed group item are the type-name
      *> specified in the TYPE clause" (8.5.2.1 -> OK), so the strongly-typed group V is not an alphanumeric data item
      *> and CALL V is refused (COBOL1681). 15.3 item 2 treats a strong group as alphanumeric for a function
      *> ARGUMENT only.
      *> Why this can fail: the class lattice answers alphanumeric for a strongly-typed group, so a screen that asked
      *> it accepted the group and read its character image as a program-name at run time.
      *> The accepted side is pb3355_call_cancel_group_targets (an alphanumeric group is a legal target).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3355CALL1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T IS TYPEDEF STRONG.
          05 F1 PIC X(8).
       01 V TYPE REC-T.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "PB3355SB" TO F1 OF V
           CALL V
           STOP RUN.
*>--- test
*> id: pb3355_call_cancel_group_targets
*> rules: [SR-14.9.4.3-1, SR-14.9.5.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3355 - the LEGAL side of ISO 14.9.4.3 SR1 and 14.9.5.3 SR1 ("Identifier-1 shall be defined as an
      *> alphanumeric ... data item", cite.py --check 14.9.5.3 "Identifier-1 shall be defined as an alphanumeric or
      *> national data item" -> OK). 8.5.2.1: "an alphanumeric group item has class and category alphanumeric"
      *> (cite.py --check 8.5.2.1 "an alphanumeric group item has class and category alphanumeric" -> OK), so a plain
      *> group whose content is the program-name is a legal target of CALL and of CANCEL: CALL activates the program the
      *> group's characters name (14.9.4.4 GR3 b), and CANCEL of the same group makes the next CALL start it afresh.
      *> Why this can fail: the category screen the strongly-typed-group refusals pb3355-call-target-strong-group and
      *> pb3355-cancel-target-strong-group rest on must still admit an alphanumeric group; a screen that refused
      *> every group (a group has no PICTURE) fails here.
      *> Expected: the called program counts its activations in WORKING-STORAGE, and 14.9.5.4 GR3 (cite.py --check
      *> 14.9.5.4 "If the program referenced by a successfully executed CANCEL statement in a run unit is
      *> subsequently called in that run unit, that program is in its initial state" -> OK) puts it in its initial
      *> state after the CANCEL, so both CALLs print COUNT=1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3355GRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TARGET-GROUP.
          05 NAME-PART PIC X(8) VALUE "PB3355CT".
       PROCEDURE DIVISION.
       MAIN.
           CALL TARGET-GROUP
           CANCEL TARGET-GROUP
           CALL TARGET-GROUP
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3355CT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ACTIVATIONS PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P.
           ADD 1 TO ACTIVATIONS
           DISPLAY "COUNT=" ACTIVATIONS
           GOBACK.
       END PROGRAM PB3355CT.
       END PROGRAM PB3355GRP.
*>--- test
*> id: pb132-call-byref-object-ref
*> rules: [SR-14.9.4.3-10]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR10's THIRD kind: a data item of class OBJECT shall not pass BY REFERENCE in a
      *> Format-1 CALL (the pointer and strongly-typed kinds are pinned by their own fixtures; one switch).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N13.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OREF USAGE OBJECT REFERENCE CBASE.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB" USING OREF
           STOP RUN.
       IDENTIFICATION DIVISION.
       CLASS-ID. CBASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS CBASE.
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
