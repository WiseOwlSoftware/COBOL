      *>--- conformance-case
      *> id: returning-locale-name-on-the-sending-item-alone
      *> rules: [2002-SR-14.7.2.2-L3.1, 2014-SR-14.8.2.2-L3.1,
      *>    GR-14.8.3.3-L3.1]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the 2023 text states the exception among its general
      *>    rules; both operands are in the compilation group"}
      *> control: returning-locale-name-on-one-side-ok
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3 (§2014:14.8.2.2, §2002:14.7.2.2), returning
      *> items: locale specifications match only where both LOCALE
      *> phrases are without a locale-name, or both with the same
      *> external identification. The item of the activated element
      *> names a locale and the receiving one none. The control names
      *> none in both. Fails if the marked line is accepted in silence,
      *> as by a compiler that looks only for a name on the receiving
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504RL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS SUITE-LOCALE-2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC Z(4)9.99 LOCALE SIZE IS 20.
       PROCEDURE DIVISION.
<<         CALL "M504RLS" AS NESTED RETURNING X
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504RLS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC Z(4)9.99 LOCALE IS US SIZE IS 20.
       PROCEDURE DIVISION RETURNING R.
           MOVE 5 TO R
           EXIT PROGRAM.
       END PROGRAM M504RLS.
       END PROGRAM M504RL.
