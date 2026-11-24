"""Unit tests for the wikitext helpers. Run: python3 -m unittest discover -s tests"""
from __future__ import annotations

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools" / "wiki"))
from mediawiki import (  # noqa: E402
    clean_markup,
    parse_factorio_recipe,
    parse_infobox,
    split_list,
)


class InfoboxTests(unittest.TestCase):
    def test_basic_fields_and_nested_templates(self):
        text = """{{Infobox
|prototype-type = item
|internal-name = advanced-circuit
|recipe = Time, 6 + Copper cable, 4 + Electronic circuit, 2
|consumers = Active provider chest + Assembl{{Translation|ing}} machine 1 + [[Iron plate|plate]]
}}<noinclude>[[Category:Infobox page]]</noinclude>"""
        info = parse_infobox(text)
        self.assertEqual(info["prototype-type"], "item")
        self.assertEqual(info["internal-name"], "advanced-circuit")
        self.assertIn("Copper cable", info["recipe"])

    def test_first_occurrence_wins_and_spacing(self):
        info = parse_infobox("{{Infobox|a = one|a = two| b =  three }}")
        self.assertEqual(info["a"], "one")
        self.assertEqual(info["b"], "three")

    def test_missing_infobox(self):
        self.assertEqual(parse_infobox("just text"), {})


class RecipeTests(unittest.TestCase):
    def test_factorio_recipe(self):
        parsed = parse_factorio_recipe("Time, 6 + Copper cable, 4 + Electronic circuit, 2 + Plastic bar, 2")
        self.assertIsNotNone(parsed)
        assert parsed is not None
        self.assertEqual(parsed["time"], 6.0)
        self.assertEqual(
            parsed["inputs"],
            [("Copper cable", 4.0), ("Electronic circuit", 2.0), ("Plastic bar", 2.0)],
        )
        self.assertEqual(parsed["outputs"], [])

    def test_explicit_output_and_quality_markup(self):
        parsed = parse_factorio_recipe(
            "Time, 15 + Carbon, 1 + Ice, 1 + Iron plate, 2 = {{Quality|Space science pack|5}}, 5"
        )
        assert parsed is not None
        self.assertEqual(parsed["outputs"], [("Space science pack", 5.0)])

    def test_not_a_recipe(self):
        self.assertIsNone(parse_factorio_recipe(""))
        self.assertIsNone(parse_factorio_recipe("Time, 3"))


class ListTests(unittest.TestCase):
    def test_split_and_clean(self):
        raw = "Active provider chest + Assembl{{Translation|ing}} machine 1 + [[Iron plate|plate]]"
        self.assertEqual(split_list(raw), ["Active provider chest", "Assembling machine 1", "plate"])

    def test_clean_quality(self):
        self.assertEqual(clean_markup("{{Quality|100%|200%|300%}}"), "100%")


if __name__ == "__main__":
    unittest.main()
