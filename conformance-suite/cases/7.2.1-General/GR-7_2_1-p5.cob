      *>--- conformance-case
      *> id: GR-7_2_1-p5
      *> rules: [GR-7.2.1-p5]
      *> accept: {from: 2023}
      *> files: [STPL.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.1: step 1 incorporates library text, step 2
      *> applies COPY REPLACING, step 3 REPLACE. COPY makes CC QQ,
      *> then REPLACE makes QQ DISPLAY. REPLACE first would make CC
      *> STOP RUN; a REPLACE that did not reach library text would
      *> leave QQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STEPORD.
       PROCEDURE DIVISION.
           REPLACE ==QQ== BY ==DISPLAY==
                   ==CC== BY ==STOP RUN==.
           COPY STPL REPLACING ==BB== BY =="COPY FIRST"==
                               ==CC== BY ==QQ==.
           REPLACE OFF.
           STOP RUN.
