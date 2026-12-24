      *>--- conformance-case
      *> id: 2002-AR-15_76_2-3-2
      *> rules: [2002-AR-15.76.2-3, 2014-AR-15.87.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.76.2 AR3: "If the LOCALE keyword is specified and
      *> locale-name-1 is specified, locale-name-1 shall be associated
      *> with a locale in the SPECIAL-NAMES paragraph. If the required
      *> locale is not available, the EC-LOCALE-MISSING exception
      *> condition is set to exist." This program has no SPECIAL-NAMES
      *> paragraph, so NO-SUCH-LOC is associated with no locale and the
      *> reference is illegal, whatever locales an implementation has;
      *> a compiler that accepts it fails. The later text has the same
      *> rule: §2014:15.87.2 AR1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNCREF2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION TEST-NUMVAL-C("1.5" LOCALE NO-SUCH-LOC)
               TO T
           DISPLAY "DONE"
           STOP RUN.
