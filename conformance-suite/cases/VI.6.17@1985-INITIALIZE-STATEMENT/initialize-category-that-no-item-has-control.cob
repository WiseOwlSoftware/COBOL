      *>--- conformance-case
      *> id: initialize-category-that-no-item-has-control
      *> rules: [1985-SR-VI.6.17.3-2, 2002-SR-14.8.19.2-3,
      *>    2014-SR-14.9.19.2-3, SR-14.9.20.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of initialize-category-that-no-item-has: S is
      *> numeric. X, the one item of G, receives P and two spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INICATNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  X PIC X(3) VALUE "XYZ".
       01  S PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE G REPLACING ALPHANUMERIC BY "P" NUMERIC BY S.
           DISPLAY "(" X ")".
           STOP RUN.
