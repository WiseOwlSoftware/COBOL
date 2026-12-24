      *>--- conformance-case
      *> id: user_words_of_the_oriya_row
      *> rules: [2014-GR-B.3.1-T1.21]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Oriya:": 0B05-0B0C, 0B0F-0B10,
      *> 0B13-0B28, 0B2A-0B30, 0B32-0B33, 0B36-0B39, 0B3D,
      *> 0B5C-0B5D, 0B5F-0B61.
      *> "The set of extended letters consists of characters from
      *> the repertoire specified in Annex B" (§2014:8.1.2.1 GR4),
      *> and a user-defined word may be formed of them. Extended
      *> letters are an optional element (§2014:A.4.5).
      *> The words hold every one of the 51 characters of the row,
      *> in its order; each ends in a hyphen and two digits.
      *> Fails if a compiler that claims extended letters leaves a
      *> character of the row out of the set: the word that holds
      *> it is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31ORI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ଅଆଇଈଉଊଋଌଏଐଓଔକଖଗଘଙଚଛଜଝଞଟଠଡଢ-01 PIC X(4) VALUE "O-01".
       01 ଣତଥଦଧନପଫବଭମଯରଲଳଶଷସହଽଡ଼ଢ଼ୟୠୡ-02 PIC X(4) VALUE "O-02".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY ଅଆଇଈଉଊଋଌଏଐଓଔକଖଗଘଙଚଛଜଝଞଟଠଡଢ-01
           DISPLAY ଣତଥଦଧନପଫବଭମଯରଲଳଶଷସହଽଡ଼ଢ଼ୟୠୡ-02
           STOP RUN.
