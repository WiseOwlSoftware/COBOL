      *>--- conformance-case
      *> id: unrelated_units_in_one_group
      *> rules: [GR-10.2-p4, FMT-10.6.1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:10.2 p4 (GR-10.2-p4): "The compilation
      *> units in a compilation group may be all or part of a run unit
      *> or may be unrelated compilation units."
      *> Two compilation units that do not refer to each other are
      *> compiled in one group and each runs as written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12U.
       PROCEDURE DIVISION.
           CALL "S12USUB".
           STOP RUN.
       END PROGRAM S12U.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12USUB.
       PROCEDURE DIVISION.
           DISPLAY "SUB".
           GOBACK.
       END PROGRAM S12USUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12LONE.
       PROCEDURE DIVISION.
           DISPLAY "LONE".
           GOBACK.
       END PROGRAM S12LONE.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12LONEC.
       END CLASS S12LONEC.
