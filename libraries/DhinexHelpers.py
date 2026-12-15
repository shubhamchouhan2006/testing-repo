"""Small pure-Python helpers for the DHINEX regression suite (standard library only).

Everything here works on text or JSON handed over by the Browser library. Nothing opens a network
connection or touches the website, so it is safe to import anywhere.
"""
import json
from pathlib import Path
from xml.etree import ElementTree as ET

ROBOT_LIBRARY_SCOPE = "GLOBAL"

_AXE_PATH = Path(__file__).resolve().parent / "vendor" / "axe.min.js"

# ---- axe-core ---------------------------------------------------------------------------------------


def get_axe_source():
    """Return the vendored axe-core 4.10.2 script as text, to be injected into the page under test."""
    return _AXE_PATH.read_text(encoding="utf-8")


AXE_RUN_SCRIPT = (
    "async () => { const result = await axe.run(document, { runOnly: { type: 'tag', values: "
    "['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'best-practice'] } }); "
    "return result.violations.map((v) => ({ id: v.id, impact: v.impact, help: v.help, "
    "nodes: v.nodes.length, targets: v.nodes.slice(0, 3).map((n) => n.target.join(' ')) })); }"
)


def get_axe_run_script():
    """Return the JavaScript that runs axe and returns a compact list of violations."""
    return AXE_RUN_SCRIPT


def filter_axe_violations(violations, impacts):
    """Keep only violations whose impact is in `impacts` (a list such as ['critical', 'serious'])."""
    wanted = {str(i).lower() for i in impacts}
    return [v for v in violations if str(v.get("impact", "")).lower() in wanted]


def describe_axe_violations(violations):
    """One readable line per violation, for a failure message."""
    if not violations:
        return "none"
    lines = []
    for v in violations:
        lines.append(
            "%s (%s): %s - %s node(s), e.g. %s"
            % (v.get("id"), v.get("impact"), v.get("help"), v.get("nodes"), "; ".join(v.get("targets", [])))
        )
    return "\n".join(lines)


# ---- Browser timing ---------------------------------------------------------------------------------

VITALS_SCRIPT = (
    "() => new Promise((resolve) => {"
    " const out = { ttfb: null, fcp: null, lcp: null, cls: 0, dcl: null, load: null, resources: 0, transferKb: 0 };"
    " const nav = performance.getEntriesByType('navigation')[0];"
    " if (nav) { out.ttfb = nav.responseStart; out.dcl = nav.domContentLoadedEventEnd; out.load = nav.loadEventEnd; }"
    " const paint = performance.getEntriesByType('paint').find((e) => e.name === 'first-contentful-paint');"
    " if (paint) out.fcp = paint.startTime;"
    " let lcp = null; let cls = 0;"
    " try {"
    " new PerformanceObserver((list) => { for (const e of list.getEntries()) lcp = e.startTime; })"
    ".observe({ type: 'largest-contentful-paint', buffered: true });"
    " new PerformanceObserver((list) => { for (const e of list.getEntries()) { if (!e.hadRecentInput) cls += e.value; } })"
    ".observe({ type: 'layout-shift', buffered: true });"
    " } catch (error) { }"
    " setTimeout(() => {"
    " out.lcp = lcp; out.cls = cls;"
    " const res = performance.getEntriesByType('resource');"
    " out.resources = res.length;"
    " out.transferKb = Math.round(((nav ? nav.transferSize || 0 : 0) + res.reduce((n, r) => n + (r.transferSize || 0), 0)) / 1024);"
    " resolve(out);"
    " }, 1500);"
    "})"
)


def get_vitals_script():
    """Return the JavaScript that reads navigation timing, paint, LCP, CLS and resource totals."""
    return VITALS_SCRIPT


# ---- Text and feed parsing --------------------------------------------------------------------------


def repeat_text(text, count):
    """Return `text` repeated `count` times, e.g. repeat_text('a', 150) for a boundary-length input."""
    return str(text) * int(count)


def parse_sitemap_locations(xml_text):
    """Return the <loc> addresses of a sitemap.xml document, in order."""
    root = ET.fromstring(xml_text)
    return [el.text.strip() for el in root.iter() if el.tag.endswith("}loc") or el.tag == "loc"]


def parse_robots_txt(text):
    """Return {'user_agents': [...], 'allow': [...], 'disallow': [...], 'sitemaps': [...]} from robots.txt."""
    result = {"user_agents": [], "allow": [], "disallow": [], "sitemaps": []}
    for raw in text.splitlines():
        line = raw.split("#", 1)[0].strip()
        if ":" not in line:
            continue
        key, value = [part.strip() for part in line.split(":", 1)]
        key = key.lower()
        if key == "user-agent":
            result["user_agents"].append(value)
        elif key == "allow":
            result["allow"].append(value)
        elif key == "disallow":
            result["disallow"].append(value)
        elif key == "sitemap":
            result["sitemaps"].append(value)
    return result


def parse_rss_feed(xml_text):
    """Return {'title': str, 'link': str, 'items': [{'title': str, 'link': str}, ...]} from an RSS 2.0 feed."""
    root = ET.fromstring(xml_text)
    channel = root.find("channel")
    if channel is None:
        raise AssertionError("The feed has no <channel> element")
    items = [
        {"title": (item.findtext("title") or "").strip(), "link": (item.findtext("link") or "").strip()}
        for item in channel.findall("item")
    ]
    return {
        "title": (channel.findtext("title") or "").strip(),
        "link": (channel.findtext("link") or "").strip(),
        "items": items,
    }


def lowercase_keys(mapping):
    """Return a copy of a headers dictionary with lower-case keys, so lookups do not depend on case."""
    return {str(k).lower(): v for k, v in dict(mapping).items()}


def to_json(value):
    """Return `value` as a JSON string, for embedding lists in JavaScript calls."""
    return json.dumps(value)
