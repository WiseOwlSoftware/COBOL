      *>--- conformance-case
      *> id: implements-parameter-active-class-named
      *> rules: [GR-9.3.8.2.3-2, 2014-GR-9.3.8.1.2-2,
      *>    2002-GR-9.3.7.1.2-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the
      *>    conformance rules between interfaces are among those
      *>    the warning mechanism checks (§2023:4.2.2)"}
      *> control:
      *>    implements-parameter-active-class-factory-added-control
      *> source-format: fixed
      *>---
      *> §2023:9.3.8.2.3 GR2d (§2014:9.3.8.1.2 GR2d, §2002:9.3.7.1.2
      *> GR2d): "If the parameter in interface-2 is described with the
      *> ACTIVE-CLASS phrase, the corresponding parameter in
      *> interface-1 is described with the ACTIVE-CLASS phrase". The
      *> parameter of the prototype is ACTIVE-CLASS and that of the
      *> method names the implementing class itself. Fails if
      *> ACTIVE-CLASS is replaced by that class before the two are
      *> compared.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. M28PAI.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
       END METHOD M.
       END INTERFACE M28PAI.
       IDENTIFICATION DIVISION.
       CLASS-ID. M28PAC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS M28PAC
           INTERFACE M28PAI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS M28PAI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE M28PAC.
       PROCEDURE DIVISION USING P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS M28PAC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28PAM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM M28PAM.
