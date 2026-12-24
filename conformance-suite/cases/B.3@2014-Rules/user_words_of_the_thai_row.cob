      *>--- conformance-case
      *> id: user_words_of_the_thai_row
      *> rules: [2014-GR-B.3.1-T1.33]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Thai:": 0E01-0E30, 0E32-0E33,
      *> 0E40-0E45, 0E46.
      *> "The set of extended letters consists of characters from
      *> the repertoire specified in Annex B" (§2014:8.1.2.1 GR4),
      *> and a user-defined word may be formed of them. Extended
      *> letters are an optional element (§2014:A.4.5).
      *> The words hold every one of the 57 characters of the row,
      *> in its order; each ends in a hyphen and two digits.
      *> Fails if a compiler that claims extended letters leaves a
      *> character of the row out of the set: the word that holds
      *> it is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31THA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 กขฃคฅฆงจฉชซฌญฎฏฐฑฒณดตถทธนบ-01 PIC X(4) VALUE "T-01".
       01 ปผฝพฟภมยรฤลฦวศษสหฬอฮฯะาำเแ-02 PIC X(4) VALUE "T-02".
       01 โใไๅๆ-03 PIC X(4) VALUE "T-03".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY กขฃคฅฆงจฉชซฌญฎฏฐฑฒณดตถทธนบ-01
           DISPLAY ปผฝพฟภมยรฤลฦวศษสหฬอฮฯะาำเแ-02
           DISPLAY โใไๅๆ-03
           STOP RUN.
