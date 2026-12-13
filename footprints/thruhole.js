module.exports = {
    params: {
        designator: 'J',
        net: undefined
    },
    body: p => `
    (module ThruHole (layer F.Cu) (tedit 5B307E4C)
    ${p.at}
    (fp_text reference "${p.ref}" (at 0 -1.8) (layer F.SilkS) ${p.ref_hide}
    (effects (font (size 1 1) (thickness 0.15)))
    )
    (pad 1 thru_hole circle (at 0 0) (size 1.7 1.7) (drill 1.0) (layers *.Cu *.Mask) ${p.net})
    )
    `
}
