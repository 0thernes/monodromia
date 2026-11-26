#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 Alexander S. Donahue
"""Zero-dependency pure-Python vector PDF & SVG publication figure generator for MONODROMIA.

Produces 5 crisp, mathematically exact vector PDF figures under paper/figures/ (compatible with
Tectonic / pdflatex \\includegraphics) plus docs/media/social-preview.svg and PNG banner preview.
"""

from __future__ import annotations

import math
from pathlib import Path
from typing import List, Tuple


class VectorPDF:
    """Minimal deterministic PDF 1.4 vector graphics emitter with Type1 Helvetica fonts."""

    def __init__(self, width: float, height: float) -> None:
        self.w = width
        self.h = height
        self.ops: List[str] = []

    def rect(self, x: float, y: float, w: float, h: float, fill=None, stroke=None, lw: float = 0.8) -> None:
        parts = ["q"]
        if fill:
            parts.append(f"{fill[0]:.3f} {fill[1]:.3f} {fill[2]:.3f} rg")
        if stroke:
            parts.append(f"{lw:.2f} w {stroke[0]:.3f} {stroke[1]:.3f} {stroke[2]:.3f} RG")
        parts.append(f"{x:.2f} {y:.2f} {w:.2f} {h:.2f} re")
        if fill and stroke:
            parts.append("B")
        elif fill:
            parts.append("f")
        elif stroke:
            parts.append("S")
        parts.append("Q")
        self.ops.append(" ".join(parts))

    def line(self, x1: float, y1: float, x2: float, y2: float, color=(0.2, 0.2, 0.2), lw: float = 0.8, dash: str = "") -> None:
        d = f"[{dash}] 0 d " if dash else ""
        self.ops.append(f"q {d}{lw:.2f} w {color[0]:.3f} {color[1]:.3f} {color[2]:.3f} RG {x1:.2f} {y1:.2f} m {x2:.2f} {y2:.2f} l S Q")

    def polyline(self, pts: List[Tuple[float, float]], color=(0.1, 0.4, 0.8), lw: float = 1.4, close: bool = False, dash: str = "") -> None:
        if len(pts) < 2:
            return
        d = f"[{dash}] 0 d " if dash else ""
        cmds = [f"q {d}{lw:.2f} w 1 J 1 j {color[0]:.3f} {color[1]:.3f} {color[2]:.3f} RG"]
        cmds.append(f"{pts[0][0]:.2f} {pts[0][1]:.2f} m")
        for x, y in pts[1:]:
            cmds.append(f"{x:.2f} {y:.2f} l")
        cmds.append("s Q" if close else "S Q")
        self.ops.append(" ".join(cmds))

    def circle(self, cx: float, cy: float, r: float, fill=None, stroke=None, lw: float = 0.8) -> None:
        k = 0.5522847498 * r
        parts = ["q"]
        if fill:
            parts.append(f"{fill[0]:.3f} {fill[1]:.3f} {fill[2]:.3f} rg")
        if stroke:
            parts.append(f"{lw:.2f} w {stroke[0]:.3f} {stroke[1]:.3f} {stroke[2]:.3f} RG")
        parts.append(
            f"{cx + r:.2f} {cy:.2f} m "
            f"{cx + r:.2f} {cy + k:.2f} {cx + k:.2f} {cy + r:.2f} {cx:.2f} {cy + r:.2f} c "
            f"{cx - k:.2f} {cy + r:.2f} {cx - r:.2f} {cy + k:.2f} {cx - r:.2f} {cy:.2f} c "
            f"{cx - r:.2f} {cy - k:.2f} {cx - k:.2f} {cy - r:.2f} {cx:.2f} {cy - r:.2f} c "
            f"{cx + k:.2f} {cy - r:.2f} {cx + r:.2f} {cy - k:.2f} {cx + r:.2f} {cy:.2f} c"
        )
        parts.append("B" if (fill and stroke) else ("f" if fill else "S"))
        parts.append("Q")
        self.ops.append(" ".join(parts))

    def text(self, x: float, y: float, s: str, size: float = 9.0, color=(0.1, 0.1, 0.1), bold: bool = False) -> None:
        esc = s.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)")
        font = "/F2" if bold else "/F1"
        self.ops.append(
            f"q {color[0]:.3f} {color[1]:.3f} {color[2]:.3f} rg BT {font} {size:.1f} Tf 1 0 0 1 {x:.2f} {y:.2f} Tm ({esc}) Tj ET Q"
        )

    def save(self, path: Path) -> None:
        stream = ("\n".join(self.ops) + "\n").encode("ascii")
        objs = [
            b"1 0 obj << /Type /Catalog /Pages 2 0 R >> endobj\n",
            b"2 0 obj << /Type /Pages /Kids [3 0 R] /Count 1 >> endobj\n",
            (
                f"3 0 obj << /Type /Page /Parent 2 0 R /MediaBox [0 0 {self.w:.2f} {self.h:.2f}] "
                f"/Resources << /Font << /F1 4 0 R /F2 5 0 R >> >> /Contents 6 0 R >> endobj\n"
            ).encode("ascii"),
            b"4 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica >> endobj\n",
            b"5 0 obj << /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >> endobj\n",
            f"6 0 obj << /Length {len(stream)} >> stream\n".encode("ascii") + stream + b"endstream endobj\n",
        ]
        out = bytearray(b"%PDF-1.4\n")
        offsets = [0]
        for obj in objs:
            offsets.append(len(out))
            out.extend(obj)
        xref_pos = len(out)
        out.extend(f"xref\n0 {len(objs) + 1}\n0000000000 65535 f \n".encode("ascii"))
        for off in offsets[1:]:
            out.extend(f"{off:010d} 00000 n \n".encode("ascii"))
        out.extend(
            f"trailer << /Size {len(objs) + 1} /Root 1 0 R >>\nstartxref\n{xref_pos}\n%%EOF\n".encode("ascii")
        )
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(bytes(out))


def build_fig1_gerono_knots(path: Path) -> None:
    pdf = VectorPDF(480, 210)
    pdf.rect(0, 0, 480, 210, fill=(1, 1, 1))
    # Panel A: Gerono Lemniscate Bipolar Lobes (W=-p left, W=+p right)
    pdf.rect(24, 28, 200, 155, fill=(0.98, 0.99, 1.0), stroke=(0.75, 0.78, 0.85))
    pdf.text(30, 190, "(a) Gerono-Turk's-Head Spectral Lemniscate", 9.5, (0.08, 0.12, 0.22), bold=True)
    cx, cy = 124, 105
    pdf.line(34, cy, 214, cy, (0.7, 0.72, 0.78), 0.6, "3 2")
    pdf.line(cx, 38, cx, 173, (0.7, 0.72, 0.78), 0.6, "3 2")
    pts = [(cx + 2 * math.cos(2 * math.pi * i / 200) * 38, cy + math.sin(4 * math.pi * i / 200) * 52) for i in range(201)]
    pdf.polyline(pts, (0.08, 0.42, 0.78), 1.8, close=True)
    pdf.circle(cx - 38, cy, 3.2, fill=(0.82, 0.18, 0.45))
    pdf.circle(cx + 38, cy, 3.2, fill=(0.06, 0.58, 0.38))
    pdf.text(cx - 64, cy - 16, "W(-1) = -p", 8.0, (0.75, 0.12, 0.40), bold=True)
    pdf.text(cx + 18, cy - 16, "W(+1) = +p", 8.0, (0.04, 0.50, 0.32), bold=True)
    pdf.text(36, 36, "Universal gap |dE| >= sqrt(3)", 7.5, (0.2, 0.25, 0.35))

    # Panel B: Cubic Discriminant Half-Plane Barrier Re(Delta) <= -783/4 < 0
    pdf.rect(256, 28, 200, 155, fill=(0.98, 0.99, 1.0), stroke=(0.75, 0.78, 0.85))
    pdf.text(262, 190, "(b) Uniform Half-Plane Barrier (nu = 0)", 9.5, (0.08, 0.12, 0.22), bold=True)
    ox, oy = 434, 105
    pdf.rect(258, 30, 176 - 102, 151, fill=(0.92, 0.98, 0.95))
    pdf.line(ox, 35, ox, 176, (0.85, 0.2, 0.25), 1.0)
    pdf.circle(ox, oy, 3.2, fill=(0.85, 0.15, 0.2))
    pdf.text(ox + 5, oy - 3, "0", 8.5, (0.8, 0.15, 0.2), bold=True)
    barrier_x = ox - 195.75 * 0.52
    pdf.line(barrier_x, 46, barrier_x, 176, (0.08, 0.52, 0.36), 0.9, "4 2")
    pdf.text(barrier_x + 4, 164, "Re = -783/4", 7.2, (0.06, 0.48, 0.32), bold=True)
    dpts = []
    for i in range(201):
        k = 2 * math.pi * i / 200
        re = -(7695 / 32) - (351 / 8) * math.cos(2 * k) - (27 / 32) * math.cos(4 * k)
        im = (621 / 8) * math.sin(k) + (27 / 8) * math.sin(3 * k)
        dpts.append((ox + re * 0.52, oy + im * 0.55))
    pdf.polyline(dpts, (0.08, 0.45, 0.72), 1.7, close=True)
    pdf.text(262, 34, "Delta(e^{ik}) in Re(w) < 0", 7.2, (0.2, 0.25, 0.35))
    pdf.save(path)


def build_fig2_ep_petermann(path: Path) -> None:
    pdf = VectorPDF(480, 205)
    pdf.rect(0, 0, 480, 205, fill=(1, 1, 1))
    # Panel A: Diverging |d lam/d eps|^2 and K_n(eps) vs Cancelled SNR_Pet^2 < 1
    pdf.rect(36, 30, 195, 148, fill=(0.985, 0.99, 1.0), stroke=(0.75, 0.78, 0.85))
    pdf.text(36, 186, "(a) EP_3 Divergence vs Exact Cancellation", 9.5, (0.08, 0.12, 0.22), bold=True)
    # x: log10(eps) in [-6, -0.5], y: log10(value) in [-1, 8]
    def mp(lx, ly):
        return (44 + ((lx + 6.0) / 5.5) * 180, 38 + ((ly + 1.0) / 9.0) * 132)
    pts_k, pts_s, pts_snr = [], [], []
    for i in range(60):
        lx = -6.0 + 5.5 * i / 59
        eps = 10.0 ** lx
        q = eps ** (2.0 / 3.0)
        geom = 1.0 + q + q * q
        k_val = (geom * geom) / (9.0 * q * q)
        s_val = 1.0 / (9.0 * q * q)
        snr = s_val / k_val
        pts_k.append(mp(lx, math.log10(k_val)))
        pts_s.append(mp(lx, math.log10(s_val)))
        pts_snr.append(mp(lx, math.log10(snr)))
    pdf.polyline(pts_k, (0.82, 0.18, 0.45), 1.8)
    pdf.polyline(pts_s, (0.12, 0.42, 0.82), 1.3, dash="4 2")
    pdf.polyline(pts_snr, (0.06, 0.58, 0.38), 2.0)
    pdf.text(114, 162, "K_3(eps) ~ eps^(-4/3)", 7.3, (0.82, 0.18, 0.45), bold=True)
    pdf.text(114, 150, "|dlam/deps|^2 (same)", 7.3, (0.12, 0.42, 0.82))
    pdf.text(50, 56, "SNR_Pet^2 = 1/S_3^2 < 1", 7.6, (0.06, 0.58, 0.38), bold=True)
    pdf.text(98, 16, "log10(|eps|): -6 to -0.5", 7.8, (0.25, 0.28, 0.35))

    # Panel B: SNR_Pet^2 vs EP Order n = 2..8 at eps = 1e-4, 1e-2, 1e-1
    pdf.rect(264, 30, 195, 148, fill=(0.985, 0.99, 1.0), stroke=(0.75, 0.78, 0.85))
    pdf.text(264, 186, "(b) Monotone Drop Across Order n = 2..8", 9.5, (0.08, 0.12, 0.22), bold=True)
    colors = [(0.06, 0.58, 0.38), (0.10, 0.45, 0.82), (0.82, 0.18, 0.45)]
    labels = ["eps = 1e-4", "eps = 1e-2", "eps = 1e-1"]
    for ci, eps in enumerate([1e-4, 1e-2, 1e-1]):
        pts = []
        for n in range(2, 9):
            q = eps ** (2.0 / n)
            geom = sum(q ** j for j in range(n))
            snr = 1.0 / (geom * geom)
            px = 276 + ((n - 2) / 6.0) * 170
            py = 38 + snr * 130
            pts.append((px, py))
            pdf.circle(px, py, 2.3, fill=colors[ci])
        pdf.polyline(pts, colors[ci], 1.5)
        pdf.text(274, 62 - ci * 11, labels[ci], 7.4, colors[ci], bold=True)
    pdf.line(270, 168, 452, 168, (0.5, 0.5, 0.5), 0.7, "3 2")
    pdf.text(274, 170, "Upper Ceiling = 1.0", 7.0, (0.4, 0.4, 0.45))
    pdf.text(320, 16, "EP Order n (2 to 8)", 7.8, (0.25, 0.28, 0.35))
    pdf.save(path)


def build_fig3_gbz_corner(path: Path) -> None:
    pdf = VectorPDF(480, 200)
    pdf.rect(0, 0, 480, 200, fill=(1, 1, 1))
    # Panel A: Hatano-Nelson PBC Ellipse vs OBC Real Collapse
    pdf.rect(28, 28, 200, 146, fill=(0.985, 0.99, 1.0), stroke=(0.75, 0.78, 0.85))
    pdf.text(28, 182, "(a) Hatano-Nelson PBC vs OBC Collapse", 9.5, (0.08, 0.12, 0.22), bold=True)
    cx, cy = 128, 101
    pdf.line(38, cy, 218, cy, (0.75, 0.78, 0.82), 0.6)
    pdf.line(cx, 38, cx, 164, (0.75, 0.78, 0.82), 0.6)
    pbc = [(cx + 5.0 * math.cos(2 * math.pi * i / 120) * 16, cy + 3.0 * math.sin(2 * math.pi * i / 120) * 16) for i in range(121)]
    pdf.polyline(pbc, (0.10, 0.48, 0.82), 1.6, close=True)
    pdf.line(cx - 4.0 * 16, cy, cx + 4.0 * 16, cy, (0.06, 0.58, 0.38), 2.5)
    for j in range(1, 17):
        ex = 4.0 * math.cos(math.pi * j / 17.0)
        pdf.circle(cx + ex * 16, cy, 2.0, fill=(0.82, 0.18, 0.45))
    pdf.text(40, 160, "PBC ellipse: tR=4, tL=1", 7.5, (0.10, 0.48, 0.82), bold=True)
    pdf.text(40, 38, "OBC collapse: [-4, +4] (Im E = 0)", 7.5, (0.06, 0.58, 0.38), bold=True)

    # Panel B: Exponential Critical Corner Threshold log10(eps_crit(2m))
    pdf.rect(258, 28, 200, 146, fill=(0.985, 0.99, 1.0), stroke=(0.75, 0.78, 0.85))
    pdf.text(258, 182, "(b) Exponential Corner Threshold eps_crit(N)", 9.5, (0.08, 0.12, 0.22), bold=True)
    for r_ratio, col, lbl, ly in [(1.5, (0.06, 0.58, 0.38), "r/l = 1.5", 62),
                                  (2.0, (0.10, 0.48, 0.82), "r/l = 2.0", 50),
                                  (3.0, (0.82, 0.18, 0.45), "r/l = 3.0", 38)]:
        pts = []
        for m in range(1, 13):
            N = 2 * m
            log_eps = -2 * m * math.log10(r_ratio) + 2 * math.log10(r_ratio)
            px = 268 + ((N - 2) / 22.0) * 178
            py = 166 + (max(-12.0, log_eps) / 12.0) * 126
            pts.append((px, py))
            pdf.circle(px, py, 2.0, fill=col)
        pdf.polyline(pts, col, 1.6)
        pdf.text(270, ly, lbl, 7.5, col, bold=True)
    pdf.text(312, 14, "Chain length N = 2m (2 to 24)", 7.8, (0.25, 0.28, 0.35))
    pdf.save(path)


def build_fig4_cep_and_pt(path: Path) -> None:
    pdf = VectorPDF(480, 200)
    pdf.rect(0, 0, 480, 200, fill=(1, 1, 1))
    # Panel A: Non-Reciprocal CEP Phase Diagram in (|rA - rB|, sqrt(-JAB*JBA))
    pdf.rect(32, 28, 196, 146, fill=(0.985, 0.99, 1.0), stroke=(0.75, 0.78, 0.85))
    pdf.text(32, 182, "(a) Non-Reciprocal CEP Phase Diagram", 9.5, (0.08, 0.12, 0.22), bold=True)
    # Line J = |rA - rB| / 2 separates Static (below) vs Chiral Time Crystal (above)
    pdf.line(36, 32, 222, 168, (0.82, 0.18, 0.45), 2.0)
    pdf.text(46, 138, "CHIRAL TIME CRYSTAL", 8.2, (0.78, 0.14, 0.42), bold=True)
    pdf.text(46, 126, "Delta_NR < 0, Omega > 0", 7.3, (0.35, 0.15, 0.28))
    pdf.text(122, 58, "STATIC PHASE", 8.2, (0.08, 0.46, 0.75), bold=True)
    pdf.text(122, 46, "Delta_NR > 0", 7.3, (0.2, 0.35, 0.5))
    pdf.text(120, 82, "CEP: J = |rA-rB|/2", 7.2, (0.82, 0.18, 0.45), bold=True)
    pdf.text(84, 14, "Gain Asymmetry |rA - rB|", 7.8, (0.25, 0.28, 0.35))

    # Panel B: PT-Symmetric Dimer Spectrum & Metric det(eta) = k^2 - g^2
    pdf.rect(260, 28, 196, 146, fill=(0.985, 0.99, 1.0), stroke=(0.75, 0.78, 0.85))
    pdf.text(260, 182, "(b) PT Dimer & Metric Degeneration", 9.5, (0.08, 0.12, 0.22), bold=True)
    # gamma/kappa in [0, 1.6]
    pts_re_p, pts_re_m, pts_im, pts_det = [], [], [], []
    for i in range(101):
        x = 1.6 * i / 100.0
        px = 268 + (x / 1.6) * 180
        if x <= 1.0:
            v = math.sqrt(max(0.0, 1.0 - x * x))
            pts_re_p.append((px, 100 + v * 52))
            pts_re_m.append((px, 100 - v * 52))
        else:
            v = math.sqrt(x * x - 1.0)
            pts_im.append((px, 100 + v * 45))
        d = max(-0.8, 1.0 - x * x)
        pts_det.append((px, 100 + d * 45))
    ep_x = 268 + (1.0 / 1.6) * 180
    pdf.line(ep_x, 32, ep_x, 170, (0.85, 0.18, 0.2), 0.9, "3 2")
    pdf.polyline(pts_re_p, (0.06, 0.58, 0.38), 1.8)
    pdf.polyline(pts_re_m, (0.06, 0.58, 0.38), 1.8)
    pdf.polyline(pts_im, (0.82, 0.18, 0.45), 1.8)
    pdf.polyline(pts_det, (0.10, 0.45, 0.82), 1.3, dash="4 2")
    pdf.circle(ep_x, 100, 3.2, fill=(0.92, 0.55, 0.05))
    pdf.text(274, 158, "Unbroken Re(E)", 7.2, (0.06, 0.58, 0.38), bold=True)
    pdf.text(392, 152, "Broken Im(E)", 7.2, (0.82, 0.18, 0.45), bold=True)
    pdf.text(274, 40, "det(eta) = 0 at EP_2", 7.2, (0.10, 0.45, 0.82), bold=True)
    pdf.text(318, 14, "Ratio gamma / kappa", 7.8, (0.25, 0.28, 0.35))
    pdf.save(path)


def build_fig5_dipole_scars(path: Path) -> None:
    pdf = VectorPDF(480, 200)
    pdf.rect(0, 0, 480, 200, fill=(1, 1, 1))
    pdf.rect(38, 28, 418, 146, fill=(0.985, 0.99, 1.0), stroke=(0.75, 0.78, 0.85))
    pdf.text(38, 182, "Exact Dipole-Conserving Frozen Scar Tower Z(L) vs Plastic-Squared Asymptote (rho^2)^L", 9.5, (0.08, 0.12, 0.22), bold=True)

    dp = [1, 2, 4, 8, 14]
    for i in range(5, 17):
        dp.append(dp[i - 1] + dp[i - 2] + dp[i - 4])
    rho2 = 1.324717957244746 ** 2
    pts_tot, pts_z, pts_p = [], [], []
    for L in range(1, 17):
        px = 52 + ((L - 1) / 15.0) * 390
        py_t = 38 + (math.log2(2 ** L) / 16.0) * 126
        py_z = 38 + (math.log2(dp[L]) / 16.0) * 126
        py_p = 38 + (math.log2(rho2 ** L) / 16.0) * 126
        pts_tot.append((px, py_t))
        pts_z.append((px, py_z))
        pts_p.append((px, py_p))
        pdf.circle(px, py_z, 2.3, fill=(0.06, 0.58, 0.38))
    pdf.polyline(pts_tot, (0.55, 0.58, 0.65), 1.3, dash="4 2")
    pdf.polyline(pts_p, (0.82, 0.18, 0.45), 1.4, dash="2 2")
    pdf.polyline(pts_z, (0.06, 0.58, 0.38), 2.0)
    pdf.text(62, 156, "Total Hilbert Space 2^L", 8.0, (0.45, 0.48, 0.55), bold=True)
    pdf.text(62, 142, "Exact Frozen Scars Z(L) = Z(L-1)+Z(L-2)+Z(L-4) (0% Skin Drift)", 8.0, (0.06, 0.58, 0.38), bold=True)
    pdf.text(62, 128, "Plastic Constant Squared Asymptote (rho^2)^L = 1.754878^L", 8.0, (0.82, 0.18, 0.45), bold=True)
    pdf.text(192, 14, "Spin-Chain Length L (1 to 16, log2 scale)", 8.0, (0.25, 0.28, 0.35))
    pdf.save(path)


def build_social_preview_svg(path: Path) -> None:
    pts_lem = []
    for i in range(181):
        t = 2 * math.pi * i / 180
        x = 640 + 250 * math.cos(t)
        y = 330 - 150 * math.sin(2 * t)
        pts_lem.append(f"{x:.1f},{y:.1f}")
    svg = f"""<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="640" viewBox="0 0 1280 640">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#070b14"/>
      <stop offset="100%" stop-color="#111d38"/>
    </linearGradient>
    <linearGradient id="knot" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0%" stop-color="#f472b6"/>
      <stop offset="50%" stop-color="#38bdf8"/>
      <stop offset="100%" stop-color="#34d399"/>
    </linearGradient>
  </defs>
  <rect width="1280" height="640" fill="url(#bg)"/>
  <g opacity="0.16" stroke="#38bdf8" stroke-width="1">
    <line x1="0" y1="330" x2="1280" y2="330"/>
    <line x1="640" y1="0" x2="640" y2="640"/>
  </g>
  <polyline points="{' '.join(pts_lem)}" fill="none" stroke="url(#knot)" stroke-width="10" stroke-linecap="round"/>
  <circle cx="390" cy="330" r="10" fill="#f472b6"/>
  <circle cx="890" cy="330" r="10" fill="#34d399"/>
  <text x="72" y="102" fill="#e6eefc" font-family="Segoe UI, Helvetica, sans-serif" font-size="64" font-weight="800" letter-spacing="6">MONODROMIA</text>
  <text x="72" y="148" fill="#38bdf8" font-family="Consolas, monospace" font-size="22">Non-Hermitian Spectral Knots · EP_n Petermann Cancellation · Anti-Newtonian CEPs · Plastic^2 Scars</text>
  <text x="72" y="546" fill="#34d399" font-family="Consolas, monospace" font-size="20">Pure Zero-Mathlib Lean 4.35.0 (98 Audited Decls · 6 Independent Kernels) · Rust · Node · WebGL2 · 48 kHz AudioWorklet</text>
  <text x="72" y="586" fill="#8fa6cc" font-family="Segoe UI, Helvetica, sans-serif" font-size="18">Alexander Stephen Donahue · Independent Researcher · ORCID 0009-0006-8168-9648 · v1.0.0</text>
</svg>
"""
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(svg, encoding="utf-8")


def main() -> int:
    root = Path(__file__).resolve().parent.parent
    fig_dir = root / "paper" / "figures"
    build_fig1_gerono_knots(fig_dir / "fig1_gerono_knots_discriminant.pdf")
    build_fig2_ep_petermann(fig_dir / "fig2_ep_petermann_cancellation.pdf")
    build_fig3_gbz_corner(fig_dir / "fig3_gbz_corner_catastrophe.pdf")
    build_fig4_cep_and_pt(fig_dir / "fig4_cep_chiral_and_pt.pdf")
    build_fig5_dipole_scars(fig_dir / "fig5_dipole_scars_plastic_sq.pdf")
    build_social_preview_svg(root / "docs" / "media" / "social-preview.svg")
    print("PASS: Generated 5 publication vector PDF figures and docs/media/social-preview.svg.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
