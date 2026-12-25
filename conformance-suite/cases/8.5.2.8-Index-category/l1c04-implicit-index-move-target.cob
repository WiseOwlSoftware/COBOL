      *>--- conformance-case
      *> id: l1c04-implicit-index-move-target
      *> rules: [GR-8.5.2.8-1, 2014-GR-8.5.2.7-1, 2014-SR-14.9.24.2-1,
      *>    2002-GR-8.5.2.6-1, 2002-SR-14.8.24.2-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The usage of the
      *>    group is in the source text"}
      *> control: l1c04-implicit-index-move-target-ok
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.8 1) (§2014:8.5.2.7 1), §2002:8.5.2.6 1)): an item
      *> "explicitly or implicitly described as usage index" is of
      *> category index. I1 takes USAGE INDEX from its group, so it is no
      *> operand of MOVE (§2023:14.9.25.3 SR1, §2014:14.9.24.2 SR1,
      *> §2002:14.8.24.2 SR1).
      *> Fails if MOVE takes an index data item for an integer item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE INDEX.
          05 I1.
          05 I2.
       PROCEDURE DIVISION.
       MAIN.
<<         MOVE 5 TO I1.
           STOP RUN.
