module.exports = {
  params: {
    designator: 'BDR',
    cutout_x: 14.0,
    cutout_y: 14.0,
    rim_width: 0.65,
    dogbone_x: 7.00,
    dogbone_y: 6.55,
    dogbone_r: 0.45,
    side: 'both', // 'both', 'F', or 'B'
  },
  body: (p) => {
    const rim = p.rim_width;
    // Overlap 0.30 mm inside the Edge.Cuts opening so the router trims the copper flush
    const overlap = 0.30;
    const stroke = rim + overlap;

    // Straight-wall rectangle centered so inner edge overlaps Edge.Cuts by 0.30 mm
    const rx = p.cutout_x / 2 + (rim - overlap) / 2;
    const ry = p.cutout_y / 2 + (rim - overlap) / 2;

    // Corner dogbone arcs hugging each semicircular relief cleanly
    const dx = p.dogbone_x;
    const dy = p.dogbone_y;
    const dr = p.dogbone_r + (rim - overlap) / 2;

    const makeRim = (layer) => `
    (fp_line (start ${-rx} ${-ry}) (end ${rx} ${-ry}) (layer "${layer}") (width ${stroke}))
    (fp_line (start ${rx} ${-ry}) (end ${rx} ${ry}) (layer "${layer}") (width ${stroke}))
    (fp_line (start ${rx} ${ry}) (end ${-rx} ${ry}) (layer "${layer}") (width ${stroke}))
    (fp_line (start ${-rx} ${ry}) (end ${-rx} ${-ry}) (layer "${layer}") (width ${stroke}))
    (fp_circle (center ${-dx} ${-dy}) (end ${-dx + dr} ${-dy}) (layer "${layer}") (width ${stroke}))
    (fp_circle (center ${dx} ${-dy}) (end ${dx + dr} ${-dy}) (layer "${layer}") (width ${stroke}))
    (fp_circle (center ${-dx} ${dy}) (end ${-dx + dr} ${dy}) (layer "${layer}") (width ${stroke}))
    (fp_circle (center ${dx} ${dy}) (end ${dx + dr} ${dy}) (layer "${layer}") (width ${stroke}))
    `;

    let layers = '';
    if (p.side === 'both' || p.side === 'F') {
      layers += makeRim('F.Cu') + makeRim('F.Mask');
    }
    if (p.side === 'both' || p.side === 'B') {
      layers += makeRim('B.Cu') + makeRim('B.Mask');
    }

    return `
    (footprint "switch_border"
    (layer "F.Cu")
    ${p.at}
    (property "Reference" "${p.ref}" (at 0 0 ${p.r}) (layer "F.Fab") (effects (font (size 1 1) (thickness 0.15))) hide)
    (property "Value" "switch_border" (at 0 0 ${p.r}) (layer "F.Fab") (effects (font (size 1 1) (thickness 0.15))) hide)
    ${layers}
    )
    `;
  },
};
