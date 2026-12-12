*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb488_condition_name_associations_ok_85
*> rules: [SR-13.16.3-24]
*> accept: [85]
*> portable: unverified
*>---
      *> kb/Work PB488 - the COBOL-85 half of the ISO 13.16.3 SR24 over-rejection guard. The screen is
      *> UNGATED, so the shapes SR24 does NOT exclude have to keep compiling at the oldest edition too. Every
      *> leg here is one COBOL-85 can write; the 2023-only shapes (a STRONG type declaration's elementary
      *> member, a national group) are pinned by conformance-suite/cases/13.16-Data-description/pb488_condition_name_associations_ok.
      *>
      *> 1) CONSECUTIVE 88s all associate with P - SR24 a) excludes an 88 from BEING a conditional variable,
      *>    which is what lets a run of them share one. P = "AB": P-AB true, P-CD false, P-AB-OR-CD true.
      *> 2) AN ALPHANUMERIC GROUP OF ALL-DISPLAY MEMBERS - SR24 c) excludes only a group "containing items
      *>    with a usage other than display". 8.8.4.2.1 makes AG's value its members' concatenation "ABCD".
      *> 3) AN 88 AFTER A LEVEL-66 ALIAS - b) excludes the alias, not the entries after it. Q-AB is true.
      *> 4) A GROUP CONTAINING AN OCCURS DEPENDING ON TABLE - 8.5.1.12.1's variable-length group is a group
      *>    with a dynamic-length item or a dynamic-capacity table subordinate, which an ODO group is not, so
      *>    h) does not reach it. "ZZZZZ" differs in the first character position under any extent, so N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-ASSOC-OK-85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC X(2) VALUE "AB".
       88 P-AB VALUE "AB".
       88 P-CD VALUE "CD".
       88 P-AB-OR-CD VALUE "AB" "CD".
       01 AG.
       88 AG-COND VALUE "ABCD".
          05 AGX PIC X(2) VALUE "AB".
          05 AGY PIC X(2) VALUE "CD".
       01 REC.
          05 RA PIC X(2) VALUE "AB".
          05 RB PIC X(2) VALUE "CD".
       66 R1 RENAMES RA THRU RB.
       01 Q PIC X(2) VALUE "AB".
       88 Q-AB VALUE "AB".
       01 ODO-G.
       88 ODO-COND VALUE "ZZZZZ".
          05 ODO-N PIC 9 VALUE 2.
          05 ODO-E PIC X(2) OCCURS 1 TO 3 DEPENDING ON ODO-N.
       PROCEDURE DIVISION.
           PB4305-LEAD.
           IF P-AB DISPLAY "P-AB=Y" ELSE DISPLAY "P-AB=N" END-IF
           IF P-CD DISPLAY "P-CD=Y" ELSE DISPLAY "P-CD=N" END-IF
           IF P-AB-OR-CD DISPLAY "P-EITHER=Y" ELSE DISPLAY "P-EITHER=N" END-IF
           IF AG-COND DISPLAY "AG=Y" ELSE DISPLAY "AG=N" END-IF
           IF Q-AB DISPLAY "Q-AB=Y" ELSE DISPLAY "Q-AB=N" END-IF
           IF ODO-COND DISPLAY "ODO=Y" ELSE DISPLAY "ODO=N" END-IF
           EXIT PROGRAM.
END PROGRAM PB488-COND-ASSOC-OK-85.
*>--- test
*> id: pb916-message-tag-inherited-picture
*> rules: [SR-13.16.3-8]
*> portable: unverified
*>---
      *> kb/Work PB916 - an INHERITED message-tag usage is reported as a message-tag usage, not as a floating-point one.
      *> ISO 13.16.3 SR8: "The PICTURE clause shall not be specified ... for an item whose usage is binary-char,
      *> binary-short, binary-long, binary-double, float-short, float-long, float-extended, index, message-tag, object
      *> reference, pointer, function-pointer, or program-pointer." (cite.py --check 13.16.3 "float-extended, index,
      *> message-tag" OK, Syntax rules 8).  13.18.60.4 GR1: "If the USAGE clause is specified or implied at a group
      *> level, it applies only to each elementary item in the group."  So `05 M PIC X.` under `01 G USAGE MESSAGE-TAG.` is an item of usage
      *> message-tag that has a PICTURE, and the screen is right to refuse it - but its message told the
      *> programmer the item was "a floating-point usage (COMP-1/COMP-2/FLOAT-SHORT...)", because the verdict's
      *> fall-through arm was the float family for every picture-less usage without a verdict of its own.
      *> The refusal now names USAGE MESSAGE-TAG, at every edition (the SR8 screen is not edition-keyed; below 2023
      *> the entry also draws COBOL0900, pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB916MTP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE MESSAGE-TAG.
          05 M PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
