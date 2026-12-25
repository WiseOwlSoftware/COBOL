      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-2
      *> rules: [2014-SR-12.3.7.2-2, SR-12.3.8.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:12.3.7.2 SR2 (§2023:12.3.8.3 SR2 the same): the literals
      *> of the AS phrases "shall be alphanumeric literals or national
      *> literals and shall be neither figurative constants nor
      *> zero-length literals". The class and the function are
      *> externalized under national literals and specified with the same
      *> literals.
      *> Fails if one of them is refused, or if another unit is found:
      *> the function returns NAT.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S021FN AS N"S021EXT".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "NAT" TO R.
       END FUNCTION S021FN.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021CL AS N"S021CLX" INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS S021CL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K AS N"S021CLX"
           FUNCTION F AS N"S021EXT".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE K.
       01 W PIC X(3).
       PROCEDURE DIVISION.
           INVOKE K "NEW" RETURNING O
           MOVE FUNCTION F TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM S021N.
