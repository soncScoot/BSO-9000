module.exports = {
  params: {
    designator: 'TP',
    label: '',
    label_x: 0,
    label_y: 1.7,
    label_align: 'center',
    net: { type: 'net', value: '' }
  },
  body: p => {
    const fJustify = p.label_align === 'center' ? '' : `(justify ${p.label_align})`;
    const bAlign = p.label_align === 'left' ? 'right' : (p.label_align === 'right' ? 'left' : '');
    const bJustify = bAlign ? `(justify ${bAlign} mirror)` : `(justify mirror)`;

    const silk = p.label ? `
    (fp_text user "${p.label}" (at ${p.label_x} ${p.label_y} ${p.r}) (layer "F.SilkS") (effects (font (size 0.8 0.8) (thickness 0.15)) ${fJustify}))
    (fp_text user "${p.label}" (at ${p.label_x} ${p.label_y} ${p.r}) (layer "B.SilkS") (effects (font (size 0.8 0.8) (thickness 0.15)) ${bJustify}))` : '';

    return `
    (footprint "thruhole" (layer "F.Cu")
    ${p.at}
    (property "Reference" "${p.ref}" (at 0 -1.7 ${p.r}) (layer "F.SilkS") ${p.ref_hide} (effects (font (size 0.8 0.8) (thickness 0.15))))
    (property "Value" "ThruHole" (at 0 1.7 ${p.r}) (layer "F.Fab") hide (effects (font (size 0.8 0.8) (thickness 0.15))))
    ${silk}
    (pad "1" thru_hole circle (at 0 0 ${p.r}) (size 1.7 1.7) (drill 1.0) (layers *.Cu *.Mask) ${p.net.str})
    )
    `;
  }
};
