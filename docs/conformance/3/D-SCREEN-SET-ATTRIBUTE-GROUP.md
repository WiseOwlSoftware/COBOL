- **D-SCREEN-SET-ATTRIBUTE-GROUP — SET ATTRIBUTE on a group whose item writes the attribute (§2023:14.9.39.4 GR11,
  §2023:13.17.4 GR1)**: `SET screen-name ATTRIBUTE` on a group changes the group's own setting, which its items inherit as
  they inherit the group's clause. **An elementary item whose own entry writes the attribute keeps its own**, by the one
  hierarchy rule:
  "the clause that appears at the lowest level of the hierarchy is the one that takes effect" (§2023:13.17.4 GR1). <!-- maintainers: Design:
  `docs/rearchitecture/DESIGN-screen-facility.md` sections 2.5 and 2.14 (row U2). -->
