module.exports = {
  params: {
    designator: 'J',
    P1: { type: 'net', value: '' },
    P2: { type: 'net', value: '' },
    P3: { type: 'net', value: '' },
    P4: { type: 'net', value: '' },
  },
  body: p => {
    const pad = (num, x, net, shape = 'oval') => `
      (pad "${num}" thru_hole ${shape} (at ${x.toFixed(2)} 0 ${p.r}) (size 1.7 1.7) (drill 1.0) (layers *.Cu *.Mask) ${net.str})`;

    return `
      (footprint "header4" (layer "F.Cu")
        ${p.at}
        (property "Reference" "${p.ref}" (at 0 -1.8 ${p.r}) (layer "F.SilkS") ${p.ref_hide} (effects (font (size 0.8 0.8) (thickness 0.15))))
        (property "Value" "Header_1x04" (at 0 1.8 ${p.r}) (layer "F.Fab") hide (effects (font (size 0.8 0.8) (thickness 0.15))))
        ${pad(1, -3.81, p.P1, 'rect')}
        ${pad(2, -1.27, p.P2)}
        ${pad(3,  1.27, p.P3)}
        ${pad(4,  3.81, p.P4)}
      )
    `;
  }
};
