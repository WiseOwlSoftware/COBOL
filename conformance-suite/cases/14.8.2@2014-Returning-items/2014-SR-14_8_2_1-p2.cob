      *>--- conformance-case
      *> id: 2014-SR-14_8_2_1-p2
      *> rules: [SR-14.8.3.2-p2, 2014-SR-14.8.2.1-p2,
      *>    2002-SR-14.7.2.1-p2, 2002-SR-14.7.2.1-p1,
      *>    2014-SR-14.8.2.1-p1, SR-14.8.3.2-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14-returning-strong-type-legal
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.2: "If either of the operands is a strongly-typed
      *> group item, both shall be of the same type." (The 2014 and
      *> 2002 rules for group returning items state the same.) The
      *> operands are the returning item of the activated element and
      *> that of the CALL statement. The sending operand is strongly
      *> typed and the receiving operand is not.
      *> The paragraph before it lets an alphanumeric group and an item
      *> of the same length conform when "neither of them is strongly
      *> typed". F and B have one length, and F is strongly typed.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14STM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF STRONG GLOBAL.
           05 PX PIC X(3).
       01 T2 TYPEDEF STRONG GLOBAL.
           05 PX PIC X(3).
       01 A TYPE T1.
       01 C TYPE T2.
       01 B.
           05 PX PIC X(3).
       PROCEDURE DIVISION.
       P1.
           MOVE SPACES TO PX OF A PX OF B PX OF C.
<<         CALL "S14STT" AS NESTED RETURNING B.
           CALL "S14STU" AS NESTED RETURNING B.
           DISPLAY PX OF A " " PX OF B.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14STT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F TYPE T1.
       PROCEDURE DIVISION RETURNING F.
       P2.
           MOVE "T" TO PX OF F
           GOBACK.
       END PROGRAM S14STT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14STU.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
           05 PX PIC X(3).
       PROCEDURE DIVISION RETURNING G.
       P3.
           MOVE "U" TO PX OF G
           GOBACK.
       END PROGRAM S14STU.
       END PROGRAM S14STM.
