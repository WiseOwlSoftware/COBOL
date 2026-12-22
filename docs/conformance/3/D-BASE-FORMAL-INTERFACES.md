- **D-BASE-FORMAL-INTERFACES — `BaseFactoryInterface` and `BaseInterface`, the interfaces that specify the class BASE,
  are not names a source unit can use.** §2002:16.1: "The following is the specification of the formal interfaces that
  are supported by the standard BASE class", and "The implementation of the BASE class shall be described with an
  IMPLEMENTS clause that references the interface defined here". §2002:16 p1 requires one thing to be provided under a
  name: "A standard class BASE shall be provided by the implementation." The text does not say whether a program may
  name the two interfaces. For it: §2002:3.1 requires an implementation to provide the normative elements of clause 16,
  and a REPOSITORY paragraph names an interface for which "there shall be information in the external repository"
  (§2002:12.2.7.2 SR9), as it names the class BASE under SR6. Against it: clause 16 provides the class, uses the
  interfaces to state what the class supports, and adds that BASE "need not be implemented in COBOL", so an
  implementation may have no such interface definitions for a repository to describe. **Determination, at every edition
  that has the class:** WiseOwl COBOL provides BASE and the semantics of its methods New and FactoryObject, and
  provides no interface under either name; a REPOSITORY paragraph that names one gets COBOL5962, as any interface with
  no information in the external repository does. An object reference that is to hold any object of a class that
  inherits BASE is described `USAGE OBJECT REFERENCE BASE`. GnuCOBOL and IBM Enterprise COBOL have no class BASE with
  these interfaces, so CLAUDE.md rule 1's precedence offers nothing below the ISO text. Overturning the determination
  means two built-in interfaces, and BASE's conformance to them, in the binder's class table.
