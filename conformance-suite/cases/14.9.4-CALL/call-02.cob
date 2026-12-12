      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4305_call_using_level_05_group_2002
      *> rules: [SR-14.9.4.3-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - A CALL argument may be a group item at any
      *>   level (14.9.4.3 SR3 names "a data item defined in the ...
      *>   working-storage ... section"; 2002 Annex F.2 item 10:
      *>   "Formerly, they had to be elementary or have a level number
      *>   of 1 or 77"). H is a level-05 group passed BY REFERENCE to a
      *>   contained program, which shows it and changes its first
      *>   half. Expected: "CDAB" (from the callee, L2 then L1) and
      *>   "ZZCD" (H after the call). It fails if the level-05 group is
      *>   refused or passed by content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305CL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 H.
               10 H1 PIC X(2) VALUE "AB".
               10 H2 PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB4305CS" USING H
           DISPLAY H
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305CS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
           05 L1 PIC X(2).
           05 L2 PIC X(2).
       PROCEDURE DIVISION USING L.
       MAIN-S.
           DISPLAY L2 L1
           MOVE "ZZ" TO L1
           GOBACK.
       END PROGRAM PB4305CS.
       END PROGRAM PB4305CL.
      *>--- test
      *> id: pb4901-call-debug-register-at-85
      *> rules: [SR-14.9.4.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB4901. §1985:X.5.2.3 SR3 - "Each of the operands in the
      *> USING phrase must have been defined as a data item in the File
      *> Section, Working-Storage Section, Communication Section, or
      *> Linkage Section" (cite.py --check OK). The '85 DEBUG-ITEM
      *> special register (§1985:XV.3.2.4 GR10, an implicit description)
      *> is defined in no section, so a subordinate of it is no CALL
      *> operand, in either CALL format and in either passing mode: the
      *> refusal names the 1985 rule, not a 2023 rule about a register
      *> that edition lacks. Both CALLs below fail, each for that rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4901A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DB1 SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF A.
       DB1-B.
           CALL "X" USING DEBUG-NAME.
           CALL "X" USING BY CONTENT DEBUG-LINE
               ON EXCEPTION CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY A.
           STOP RUN.
      *>--- test
      *> id: l1_call_by_reference_receiving_operand
      *> rules: [SR-14.9.4.3-5]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.4.3 SR5 — "If the BY REFERENCE phrase is specified or implied for an identifier-2 and
      *> identifier-2 is not an address-identifier, it is a receiving operand."
      *> (cite.py --check 14.9.4.3 "If the BY REFERENCE phrase is specified or implied for an identifier-2
      *> and identifier-2 is not an address-identifier, it is a receiving operand." -> OK, §2023:14.9.4.3
      *> Syntax rules 5.)
      *>
      *> DERIVED BEFORE MEASURING. "Receiving operand" is an observable property, not a label: the callee
      *> stores into the formal parameter and the store reaches the CALLER's storage, because a BY
      *> REFERENCE argument's formal "occupies the same storage area as the argument" (§2023:14.2.3 GR8). SR5's condition has
      *> two halves and both are pinned here:
      *>   · "specified"  — CALL … USING BY REFERENCE WS-REF ;
      *>   · "or IMPLIED" — CALL … USING WS-BARE, a bare argument, whose mode is BY REFERENCE by default.
      *> The contrast arm is SR4's, which classifies a BY CONTENT identifier-2 as a SENDING operand: the
      *> callee's store must NOT reach the caller.
      *>
      *> DERIVED VALUES. The callee adds 5 to its formal on every activation.
      *>   REF=  15   10 + 5 — the BY REFERENCE store reached the caller's item.
      *>   BARE=  25  20 + 5 — the IMPLIED BY REFERENCE mode did the same.
      *>   CON=  30   30 unchanged — BY CONTENT is a sending operand (SR4), so the callee wrote a
      *>              detached copy and the caller's item is untouched. Were the mode threaded wrongly
      *>              this line would read CON=0035 and the whole classification would be unwitnessed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CBRMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REF  PIC 9(4) VALUE 10.
       01 WS-BARE PIC 9(4) VALUE 20.
       01 WS-CON  PIC 9(4) VALUE 30.
       01  WS-REF-E PIC ZZZ9.
       01  WS-BARE-E PIC ZZZ9.
       01  WS-CON-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           CALL "L1CBRSUB" USING BY REFERENCE WS-REF
           CALL "L1CBRSUB" USING WS-BARE
           CALL "L1CBRSUB" USING BY CONTENT WS-CON
           MOVE WS-REF TO WS-REF-E
           DISPLAY "REF=" WS-REF-E
           MOVE WS-BARE TO WS-BARE-E
           DISPLAY "BARE=" WS-BARE-E
           MOVE WS-CON TO WS-CON-E
           DISPLAY "CON=" WS-CON-E
           EXIT PROGRAM.
       END PROGRAM L1CBRMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CBRSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(4).
       PROCEDURE DIVISION USING LK-N.
       P.
           ADD 5 TO LK-N
           EXIT PROGRAM.
       END PROGRAM L1CBRSUB.
