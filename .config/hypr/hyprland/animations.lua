hl.config({
    animations = {
        enabled = true,
        bezier = {
            "overshot, 0.05, 1.35, 0.25, 1.04",
            "bounce_in, 0.15, 1.85, 0.45, 1.0",
            "spring, 0.1, 1.55, 0.35, 1.02",
        },
        animation = {
            "global, 1, 7, spring",
            "border, 1, 8, overshot",
            "windows, 1, 7, overshot, popin 75%",
            "windowsIn, 1, 8, bounce_in, popin 70%",
            "windowsOut, 1, 5, overshot, popin 80%",
            "fadeIn, 1, 5, spring",
            "fadeOut, 1, 4, overshot",
            "fade, 1, 5, spring",
            "layers, 1, 6, overshot, popin 80%",
            "layersIn, 1, 7, bounce_in, popin 75%",
            "layersOut, 1, 5, overshot, popin 80%",
            "fadeLayersIn, 1, 5, spring",
            "fadeLayersOut, 1, 4, overshot",
            "workspaces, 1, 6, overshot, slide",
            "specialWorkspace, 1, 7, bounce_in, slidevert 15%",
        },
    },
})
