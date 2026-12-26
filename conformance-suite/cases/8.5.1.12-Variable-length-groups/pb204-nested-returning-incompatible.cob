      *>--- conformance-case
      *> id: pb204-nested-returning-incompatible
      *> rules: [SR-14.8.3.2-p3, 2014-SR-14.8.2.1-p3,
      *>    2014-SR-14.9.4.2-25, GR-8.5.1.12.1-3, SR-13.7.3-3,
      *>    SR-14.9.4.3-25, 2014-SR-14.8.2.1-p1, SR-14.8.3.2-p1]
      *> flag: {kind: syntax, at: {from: 2014}, why: "The general rules of variable-length groups say which groups are compatible."}
      *> control: strong14-vlg-returning-legal
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.2: "If either the sending or the receiving
      *> operand is a variable length group, the sending operand and
      *> the receiving operand shall be compatible, as described in
      *> 8.5.1.12, Variable-length groups." The dynamic-length item of
      *> one group starts at another relative byte position than that
      *> of the other. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VLM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VG.
           05 VF PIC X(3).
           05 VD PIC X DYNAMIC LENGTH.
           05 VT OCCURS DYNAMIC TO 5.
               10 VE PIC X(2).
           05 VZ PIC X.
       01 VPOS.
           05 QF PIC X(2).
           05 QD PIC X DYNAMIC LENGTH.
           05 QG PIC X.
           05 QT OCCURS DYNAMIC TO 5.
               10 QE PIC X(2).
           05 QZ PIC X.
       01 VNODYN.
           05 YF PIC X(3).
           05 YT OCCURS DYNAMIC TO 5.
               10 YE PIC X(2).
           05 YZ PIC X.
       01 VTAB.
           05 BF PIC X(3).
           05 BD PIC X DYNAMIC LENGTH.
           05 BG PIC X(2).
           05 BT OCCURS DYNAMIC TO 5.
               10 BE PIC X(2).
           05 BZ PIC X.
       01 VWIDE.
           05 WF PIC X(3).
           05 WD PIC X DYNAMIC LENGTH.
           05 WT OCCURS DYNAMIC TO 5.
               10 WE PIC X(3).
           05 WZ PIC X.
       01 VELEM.
           05 MF PIC X(3).
           05 MD PIC X DYNAMIC LENGTH.
           05 MT OCCURS DYNAMIC TO 5.
               10 ME PIC X(2).
               10 MN PIC X DYNAMIC LENGTH.
           05 MZ PIC X.
       01 E PIC X(6).
       01 FG.
           05 FG1 PIC X(6).
       PROCEDURE DIVISION.
       P1.
<<         CALL "S14VLS" AS NESTED RETURNING VPOS.
           CALL "S14VLF" AS NESTED RETURNING FG.
           DISPLAY "COMPATIBLE".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VLS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
           05 LF PIC X(3).
           05 LD PIC X DYNAMIC LENGTH.
           05 LT OCCURS DYNAMIC TO 5.
               10 LE PIC X(2).
           05 LZ PIC X.
       PROCEDURE DIVISION RETURNING LG.
       P2.
           GOBACK.
       END PROGRAM S14VLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VLF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 HG.
           05 HG1 PIC X(6).
       PROCEDURE DIVISION RETURNING HG.
       P3.
           GOBACK.
       END PROGRAM S14VLF.
       END PROGRAM S14VLM.
