module.exports = {
  params: {
    designator: 'MCU',
    orientation: 'up',
    GP10: { type: 'net', value: 'GP10' },
    GP0:  { type: 'net', value: 'GP0' },
    GP1:  { type: 'net', value: 'GP1' },
    GND1: { type: 'net', value: 'GND' },
    GND2: { type: 'net', value: 'GND' },
    GP2:  { type: 'net', value: 'GP2' },
    GP3:  { type: 'net', value: 'GP3' },
    GP4:  { type: 'net', value: 'GP4' },
    GP5:  { type: 'net', value: 'GP5' },
    GP6:  { type: 'net', value: 'GP6' },
    GP7:  { type: 'net', value: 'GP7' },
    GP8:  { type: 'net', value: 'GP8' },
    GP9:  { type: 'net', value: 'GP9' },
    GP11: { type: 'net', value: 'GP11' },
    RAW:  { type: 'net', value: 'RAW' },
    GND3: { type: 'net', value: 'GND' },
    RST:  { type: 'net', value: 'RST' },
    VCC:  { type: 'net', value: 'VCC' },
    GP29: { type: 'net', value: 'GP29' },
    GP28: { type: 'net', value: 'GP28' },
    GP27: { type: 'net', value: 'GP27' },
    GP26: { type: 'net', value: 'GP26' },
    GP22: { type: 'net', value: 'GP22' },
    GP20: { type: 'net', value: 'GP20' },
    GP23: { type: 'net', value: 'GP23' },
    GP21: { type: 'net', value: 'GP21' },
  },
  body: p => {
    const xSign = p.orientation === 'down' ? -1 : 1;
    const leftX = -7.62 * xSign;
    const rightX = 7.62 * xSign;
    const leftTextX = -6.15 * xSign;
    const rightTextX = 6.15 * xSign;
    const leftFrontJustify = xSign === 1 ? 'left' : 'right';
    const rightFrontJustify = xSign === 1 ? 'right' : 'left';
    const leftBackJustify = xSign === 1 ? 'right' : 'left';
    const rightBackJustify = xSign === 1 ? 'left' : 'right';

    const compLeft = [
      { net: p.GP10, label: 'GP10' },
      { net: p.GP0,  label: 'GP0' },
      { net: p.GP1,  label: 'GP1' },
      { net: p.GND1, label: 'GND' },
      { net: p.GND2, label: 'GND' },
      { net: p.GP2,  label: 'GP2' },
      { net: p.GP3,  label: 'GP3' },
      { net: p.GP4,  label: 'GP4' },
      { net: p.GP5,  label: 'GP5' },
      { net: p.GP6,  label: 'GP6' },
      { net: p.GP7,  label: 'GP7' },
      { net: p.GP8,  label: 'GP8' },
      { net: p.GP9,  label: 'GP9' },
    ];
    const compRight = [
      { net: p.GP11, label: 'GP11' },
      { net: p.RAW,  label: '5V' },
      { net: p.GND3, label: 'GND' },
      { net: p.RST,  label: 'RST' },
      { net: p.VCC,  label: '3V3' },
      { net: p.GP29, label: 'GP29' },
      { net: p.GP28, label: 'GP28' },
      { net: p.GP27, label: 'GP27' },
      { net: p.GP26, label: 'GP26' },
      { net: p.GP22, label: 'GP22' },
      { net: p.GP20, label: 'GP20' },
      { net: p.GP23, label: 'GP23' },
      { net: p.GP21, label: 'GP21' },
    ];

    const pad = (num, x, y, net, shape = 'oval') => `
      (pad "${num}" thru_hole ${shape} (at ${x.toFixed(2)} ${y.toFixed(2)} ${p.r}) (size 1.7 1.7) (drill 1.0) (layers *.Cu *.Mask) ${net.str})`;

    const label = (text, x, y, fJustify, bJustify) => `
      (fp_text user "${text}" (at ${x.toFixed(2)} ${y.toFixed(2)} ${p.r}) (layer "F.SilkS") (effects (font (size 0.8 0.8) (thickness 0.15)) (justify ${fJustify})))
      (fp_text user "${text}" (at ${x.toFixed(2)} ${y.toFixed(2)} ${p.r}) (layer "B.SilkS") (effects (font (size 0.8 0.8) (thickness 0.15)) (justify ${bJustify} mirror)))`;

    let pads = '';
    let labels = '';
    for (let i = 0; i < 13; i++) {
      const y = -15.24 + i * 2.54;
      pads += pad(i + 1, leftX, y, compLeft[i].net, i === 0 ? 'rect' : 'oval');
      pads += pad(i + 14, rightX, y, compRight[i].net);
      labels += label(compLeft[i].label, leftTextX, y, leftFrontJustify, leftBackJustify);
      labels += label(compRight[i].label, rightTextX, y, rightFrontJustify, rightBackJustify);
    }

    return `
      (footprint "rp2040_promicro" (layer "F.Cu")
        ${p.at}
        (property "Reference" "${p.ref}" (at 0 0 ${p.r}) (layer "F.SilkS") ${p.ref_hide} (effects (font (size 1 1) (thickness 0.15))))
        (property "Value" "RP2040_ProMicro_31pin" (at 0 2 ${p.r}) (layer "F.Fab") hide (effects (font (size 1 1) (thickness 0.15))))
        (fp_line (start -8.89 -16.70) (end 8.89 -16.70) (layer "F.SilkS") (width 0.15))
        (fp_line (start 8.89 -16.70) (end 8.89 16.70) (layer "F.SilkS") (width 0.15))
        (fp_line (start 8.89 16.70) (end -8.89 16.70) (layer "F.SilkS") (width 0.15))
        (fp_line (start -8.89 16.70) (end -8.89 -16.70) (layer "F.SilkS") (width 0.15))
        (fp_line (start -8.89 -16.70) (end 8.89 -16.70) (layer "B.SilkS") (width 0.15))
        (fp_line (start 8.89 -16.70) (end 8.89 16.70) (layer "B.SilkS") (width 0.15))
        (fp_line (start 8.89 16.70) (end -8.89 16.70) (layer "B.SilkS") (width 0.15))
        (fp_line (start -8.89 16.70) (end -8.89 -16.70) (layer "B.SilkS") (width 0.15))
        (fp_line (start -4.5 -16.70) (end -4.5 -18.20) (layer "F.Fab") (width 0.15))
        (fp_line (start -4.5 -18.20) (end 4.5 -18.20) (layer "F.Fab") (width 0.15))
        (fp_line (start 4.5 -18.20) (end 4.5 -16.70) (layer "F.Fab") (width 0.15))
        (fp_line (start -4.5 -16.70) (end -4.5 -18.20) (layer "B.Fab") (width 0.15))
        (fp_line (start -4.5 -18.20) (end 4.5 -18.20) (layer "B.Fab") (width 0.15))
        (fp_line (start 4.5 -18.20) (end 4.5 -16.70) (layer "B.Fab") (width 0.15))
        ${labels}
        ${pads}
      )
    `;
  }
};
