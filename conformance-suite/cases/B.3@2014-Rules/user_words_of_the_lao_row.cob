      *>--- conformance-case
      *> id: user_words_of_the_lao_row
      *> rules: [2014-GR-B.3.1-T1.35]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Lao:": 0E81-0E82, 0E84, 0E87-0E88,
      *> 0E8A, 0E8D, 0E94-0E97, 0E99-0E9F, 0EA1-0EA3, 0EA5, 0EA7,
      *> 0EAA-0EAB, 0EAD-0EB0, 0EB2-0EB3, 0EBD, 0EC0-0EC4, 0EC6,
      *> 0EDC-0EDD.
      *> "The set of extended letters consists of characters from
      *> the repertoire specified in Annex B" (§2014:8.1.2.1 GR4),
      *> and a user-defined word may be formed of them. Extended
      *> letters are an optional element (§2014:A.4.5).
      *> The words hold every one of the 40 characters of the row,
      *> in its order; each ends in a hyphen and two digits.
      *> Fails if a compiler that claims extended letters leaves a
      *> character of the row out of the set: the word that holds
      *> it is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31LAO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ກຂຄງຈຊຍດຕຖທນບປຜຝພຟມຢຣລວສຫອ-01 PIC X(4) VALUE "L-01".
       01 ຮຯະາຳຽເແໂໃໄໆໜໝ-02 PIC X(4) VALUE "L-02".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY ກຂຄງຈຊຍດຕຖທນບປຜຝພຟມຢຣລວສຫອ-01
           DISPLAY ຮຯະາຳຽເແໂໃໄໆໜໝ-02
           STOP RUN.
