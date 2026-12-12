from __future__ import annotations

from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "LumenNotes" / "Resources" / "Samples"


def escape(text: str) -> str:
    return text.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)")


def page_stream(title: str, subtitle: str, lines: list[str], show_grid: bool) -> str:
    parts = [
        "BT",
        "/F1 26 Tf",
        f"72 704 Td ({escape(title)}) Tj",
        "/F1 12 Tf",
        f"0 -28 Td ({escape(subtitle)}) Tj",
        "/F1 14 Tf",
    ]
    for index, line in enumerate(lines):
        parts.append(f"0 -34 Td ({escape(line)}) Tj")
        if index == 0:
            parts.append("/F1 14 Tf")
    parts.append("ET")

    if show_grid:
        parts.extend([
            "q",
            "0.82 0.86 0.90 RG 0.7 w",
            "72 90 468 560 re S",
            "0.88 0.91 0.94 RG 0.5 w",
        ])
        for y in range(120, 650, 36):
            parts.append(f"72 {y} m 540 {y} l S")
        parts.append("Q")

    return "\n".join(parts)


def make_pdf(path: Path, title: str, subtitle: str, pages: list[tuple[str, list[str], bool]]) -> None:
    objects: list[str] = []

    def add(body: str) -> int:
        objects.append(body)
        return len(objects)

    catalog_id = add("<< /Type /Catalog /Pages 2 0 R >>")
    pages_id = 2
    objects.append("__PAGES_PLACEHOLDER__")
    font_id = add("<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>")
    page_ids: list[int] = []

    for index, (page_title, lines, grid) in enumerate(pages):
        content = page_stream(page_title, subtitle, lines, grid)
        content_id = len(objects) + 2
        page_id = len(objects) + 1
        page_ids.append(page_id)
        objects.append(
            f"<< /Type /Page /Parent {pages_id} 0 R "
            f"/MediaBox [0 0 612 792] "
            f"/Resources << /Font << /F1 {font_id} 0 R >> >> "
            f"/Contents {content_id} 0 R >>"
        )
        objects.append(
            f"<< /Length {len(content.encode('latin-1'))} >>\nstream\n{content}\nendstream"
        )

    kids = " ".join(f"{page_id} 0 R" for page_id in page_ids)
    objects[pages_id - 1] = (
        f"<< /Type /Pages /Kids [{kids}] /Count {len(page_ids)} >>"
    )

    output = bytearray(b"%PDF-1.4\n%\xe2\xe3\xcf\xd3\n")
    offsets = [0]
    for obj_id, body in enumerate(objects, start=1):
        offsets.append(len(output))
        output.extend(f"{obj_id} 0 obj\n{body}\nendobj\n".encode("latin-1"))

    xref_offset = len(output)
    output.extend(f"xref\n0 {len(objects) + 1}\n".encode("latin-1"))
    output.extend(b"0000000000 65535 f \n")
    for offset in offsets[1:]:
        output.extend(f"{offset:010d} 00000 n \n".encode("latin-1"))
    output.extend(
        f"trailer\n<< /Size {len(objects) + 1} /Root {catalog_id} 0 R >>\n"
        f"startxref\n{xref_offset}\n%%EOF\n".encode("latin-1")
    )

    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(output)


def main() -> None:
    make_pdf(
        OUTPUT / "linear-algebra-lecture.pdf",
        "Linear Algebra",
        "Lecture 04 - Vector spaces and bases",
        [
            (
                "Linear Algebra",
                [
                    "1. Vector spaces",
                    "2. Spanning sets",
                    "3. Linear independence",
                    "4. Basis and dimension",
                ],
                True,
            ),
            (
                "Vector spaces",
                [
                    "A vector space V over R is closed under addition",
                    "and scalar multiplication.",
                    "",
                    "Examples: R^n, polynomials, matrices.",
                    "Every element can be written as a linear combination",
                    "of a spanning set.",
                ],
                False,
            ),
            (
                "Basis and dimension",
                [
                    "A basis is a linearly independent spanning set.",
                    "",
                    "dim(R^n) = n",
                    "dim(P_n) = n + 1",
                    "",
                    "Coordinates are unique once a basis is chosen.",
                ],
                True,
            ),
        ],
    )

    make_pdf(
        OUTPUT / "organic-chemistry-notes.pdf",
        "Organic Chemistry",
        "Reaction mechanisms - concise review",
        [
            (
                "Organic Chemistry",
                [
                    "1. Nucleophilic substitution",
                    "2. Elimination reactions",
                    "3. Electrophilic addition",
                    "4. Carbonyl chemistry",
                ],
                False,
            ),
            (
                "SN1 and SN2",
                [
                    "SN2: concerted backside attack, inversion.",
                    "SN1: carbocation intermediate, racemization.",
                    "",
                    "Solvent, leaving group and substrate matter.",
                    "Tertiary substrates favor SN1.",
                ],
                True,
            ),
            (
                "Carbonyl reactions",
                [
                    "Aldehydes are more reactive than ketones.",
                    "Nucleophiles attack the carbonyl carbon.",
                    "",
                    "Protect, activate, and control stereochemistry.",
                ],
                False,
            ),
        ],
    )

    make_pdf(
        OUTPUT / "weekly-study-planner.pdf",
        "Weekly Study Planner",
        "A printable page for planning deep work",
        [
            (
                "Weekly Study Planner",
                [
                    "Monday",
                    "Tuesday",
                    "Wednesday",
                    "Thursday",
                    "Friday",
                    "Saturday",
                    "Sunday",
                ],
                True,
            ),
            (
                "Deep work blocks",
                [
                    "Focus block 1: 09:00 - 10:30",
                    "Focus block 2: 11:00 - 12:30",
                    "Review block:   16:00 - 17:00",
                    "",
                    "Write down one concrete outcome per block.",
                ],
                False,
            ),
        ],
    )


if __name__ == "__main__":
    main()
