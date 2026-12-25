      *>--- conformance-case
      *> id: expands-too-few-parameters-control
      *> rules: [GR-12.3.8.4-5, 2014-GR-12.3.7.3-5, 2002-GR-12.2.7.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of expands-too-few-parameters: the specifier
      *> gives two parameters.
       IDENTIFICATION DIVISION.
       CLASS-ID. FEWCBXK.
       END CLASS FEWCBXK.
       IDENTIFICATION DIVISION.
       CLASS-ID. FEWCPAK USING EL1 EL2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EL1
           CLASS EL2.
       END CLASS FEWCPAK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEWCMNK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FEWCBXK
           CLASS FEWCPAK
           CLASS FEWCXK EXPANDS FEWCPAK USING FEWCBXK FEWCBXK.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM FEWCMNK.
