## The census measures the rows PB2406 removes at zero

The census recorded at main be04adfc40 (`python scripts/arch/census.py`, evidence
`docs/rearchitecture/evidence/arch-census/be04adfc4079cfcde4a355c0d9f002b2a5ef0c7e.json`) and the ratchet
(`WISEOWL_COBOL_ARCH_EDGES_RATCHET=1`, ArchitectureEdgesDriftTests.EveryProductDependency: Passed 1/1) deleted every
census-only tolerated row naming PB2406 from `docs/rearchitecture/architecture-edges.json`: their uses are zero. The
moves are in the code (PlaceCursor and ExternalConditions under Compiler/Binding/Model; CompilationInputs, with the
CompileClock seam, under Frontend/Common). Status flips to landed (DESIGN-architecture-review §8.1 "The landing of a remover").
