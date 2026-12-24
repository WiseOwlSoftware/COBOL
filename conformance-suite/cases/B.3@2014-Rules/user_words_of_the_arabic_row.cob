      *>--- conformance-case
      *> id: user_words_of_the_arabic_row
      *> rules: [2014-GR-B.3.1-T1.7]
      *> accept: [2014]
      *> requires: [A.4.6]
      *> source-format: fixed
      *>---
      *> §2014:B.3.1, the row "Arabic:": 0621-063A, 0640,
      *> 0641-064A, 0671-06D3, 06D5, 06E5-06E6, 06FA-06FC.
      *> "The set of extended letters consists of characters from
      *> the repertoire specified in Annex B" (§2014:8.1.2.1 GR4),
      *> and a user-defined word may be formed of them. Extended
      *> letters are an optional element (§2014:A.4.5).
      *> The words hold every one of the 142 characters of the
      *> row, in its order; each ends in a hyphen and two digits.
      *> Fails if a compiler that claims extended letters leaves a
      *> character of the row out of the set: the word that holds
      *> it is then refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B31ARB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ءآأؤإئابةتثجحخدذرزسشصضطظعغ-01 PIC X(4) VALUE "A-01".
       01 ـفقكلمنهوىيٱٲٳٴٵٶٷٸٹٺٻټٽپٿ-02 PIC X(4) VALUE "A-02".
       01 ڀځڂڃڄڅچڇڈډڊڋڌڍڎڏڐڑڒړڔڕږڗژڙ-03 PIC X(4) VALUE "A-03".
       01 ښڛڜڝڞڟڠڡڢڣڤڥڦڧڨکڪګڬڭڮگڰڱڲڳ-04 PIC X(4) VALUE "A-04".
       01 ڴڵڶڷڸڹںڻڼڽھڿۀہۂۃۄۅۆۇۈۉۊۋیۍ-05 PIC X(4) VALUE "A-05".
       01 ێۏېۑےۓەۥۦۺۻۼ-06 PIC X(4) VALUE "A-06".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY ءآأؤإئابةتثجحخدذرزسشصضطظعغ-01
           DISPLAY ـفقكلمنهوىيٱٲٳٴٵٶٷٸٹٺٻټٽپٿ-02
           DISPLAY ڀځڂڃڄڅچڇڈډڊڋڌڍڎڏڐڑڒړڔڕږڗژڙ-03
           DISPLAY ښڛڜڝڞڟڠڡڢڣڤڥڦڧڨکڪګڬڭڮگڰڱڲڳ-04
           DISPLAY ڴڵڶڷڸڹںڻڼڽھڿۀہۂۃۄۅۆۇۈۉۊۋیۍ-05
           DISPLAY ێۏېۑےۓەۥۦۺۻۼ-06
           STOP RUN.
