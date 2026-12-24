      *>--- conformance-case
      *> id: user_words_of_the_tamil_row
      *> rules: [2014-GR-B.3.1-T1.23]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Tamil:": 0B85-0B8A, 0B8E-0B90,
      *> 0B92-0B95, 0B99-0B9A, 0B9C, 0B9E-0B9F, 0BA3-0BA4,
      *> 0BA8-0BAA, 0BAE-0BB5, 0BB7-0BB9.
      *> "The set of extended letters consists of characters from
      *> the repertoire specified in Annex B" (§2014:8.1.2.1 GR4),
      *> and a user-defined word may be formed of them. Extended
      *> letters are an optional element (§2014:A.4.5).
      *> The words hold every one of the 34 characters of the row,
      *> in its order; each ends in a hyphen and two digits.
      *> Fails if a compiler that claims extended letters leaves a
      *> character of the row out of the set: the word that holds
      *> it is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31TAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 அஆஇஈஉஊஎஏஐஒஓஔகஙசஜஞடணதநனபமயர-01 PIC X(4) VALUE "T-01".
       01 றலளழவஷஸஹ-02 PIC X(4) VALUE "T-02".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY அஆஇஈஉஊஎஏஐஒஓஔகஙசஜஞடணதநனபமயர-01
           DISPLAY றலளழவஷஸஹ-02
           STOP RUN.
