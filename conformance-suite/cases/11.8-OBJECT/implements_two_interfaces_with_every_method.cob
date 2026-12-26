      *>--- conformance-case
      *> id: implements_two_interfaces_with_every_method
      *> rules: [SR-11.8.3-2, 2014-SR-11.8.2-2, 2002-SR-11.7.2-2,
      *>    GR-11.3.4-1, 2014-GR-9.3.8.1.2-p1, 2002-GR-11.2.3-1,
      *>    2014-GR-11.3.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:11.8.3 SR2 (§2014:11.8.2 SR2, §2002:11.7.2 SR2): "Each
      *> method prototype in each implemented interface shall be such
      *> that the object interface of this class conforms to all
      *> implemented interfaces." The object has a method for each
      *> prototype of both interfaces. The control of
      *> implements-second-prototype-missing and of
      *> implements-second-interface-missing.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2AK.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-ONE.
       PROCEDURE DIVISION.
       END METHOD M-ONE.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-TWO.
       PROCEDURE DIVISION.
       END METHOD M-TWO.
       END INTERFACE I2AK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2BK.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-THREE.
       PROCEDURE DIVISION.
       END METHOD M-THREE.
       END INTERFACE I2BK.
       IDENTIFICATION DIVISION.
       CLASS-ID. C2IK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I2AK
           INTERFACE I2BK.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS I2AK I2BK.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-ONE.
       PROCEDURE DIVISION.
           DISPLAY "M-ONE".
       END METHOD M-ONE.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-TWO.
       PROCEDURE DIVISION.
           DISPLAY "M-TWO".
       END METHOD M-TWO.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-THREE.
       PROCEDURE DIVISION.
           DISPLAY "M-THREE".
       END METHOD M-THREE.
       END OBJECT.
       END CLASS C2IK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2IK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C2IK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE C2IK.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE C2IK "NEW" RETURNING O
           INVOKE O "M-ONE"
           INVOKE O "M-TWO"
           INVOKE O "M-THREE"
           STOP RUN.
       END PROGRAM P2IK.
