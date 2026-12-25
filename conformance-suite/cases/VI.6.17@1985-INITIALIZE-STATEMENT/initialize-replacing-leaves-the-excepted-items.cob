      *>--- conformance-case
      *> id: initialize-replacing-leaves-the-excepted-items
      *> rules: [1985-GR-VI.6.17.4-2, 1985-GR-VI.6.17.4-3,
      *>    1985-GR-VI.6.17.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.17.4 GR2, of the REPLACING phrase: "All such
      *> elementary receiving fields, including all occurrences of table
      *> items within the group, are affected; the only exceptions are
      *> those fields specified in general rules 3 and 4."
      *> NUMERIC is the category named. HN is numeric and becomes 3. The
      *> excepted fields stay as they are: HR, numeric, which contains
      *> the REDEFINES clause (GR4), so HO keeps AB; the elementary
      *> FILLER item after HN, numeric, keeps 5; and the index data item
      *> HI keeps the index of occurrence 2 (GR3).
      *> Fails if the exceptions are made only where the REPLACING
      *> phrase is absent.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INIREXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  H.
           05  HI USAGE INDEX.
           05  HO PIC X(2).
           05  HR REDEFINES HO PIC 9(2).
           05  HG.
               10  HN PIC 9.
               10  FILLER PIC 9.
       01  K PIC 9.
       01  K-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 2.
           SET HI TO IX.
           MOVE "AB" TO HO.
           MOVE "55" TO HG.
           INITIALIZE H REPLACING NUMERIC DATA BY 3.
           DISPLAY "HO " HO.
           DISPLAY "HG " HG.
           SET IX TO 1.
           SET IX TO HI.
           SET K TO IX.
           MOVE K TO K-E.
           DISPLAY "HI " K-E.
           STOP RUN.
