// Leave a text field with "jk" or "kj", like insert mode in nvim.
// Loaded on every page by the tridactylrc (autocmd DocLoad ... js -r).
//
// Tridactyl's own insert-mode binds can't do this: a bind on "jk" swallows every
// "j" while it waits for the next key. Here the first letter is typed normally;
// if the other one follows within TIMEOUT ms, the first is deleted and the field
// loses focus, which puts Tridactyl back in normal mode.
(() => {
    if (window.__triJkEscape) return
    window.__triJkEscape = true

    const TIMEOUT = 250 // ms, same as timeoutlen in nvim
    const PAIRS = { j: "k", k: "j" }
    let last = null
    let lastTime = 0

    const isEditable = el =>
        el &&
        (el.isContentEditable ||
            el.tagName === "TEXTAREA" ||
            (el.tagName === "INPUT" &&
                /^(text|search|email|url|tel|password|)$/i.test(el.type)))

    document.addEventListener(
        "keydown",
        e => {
            const el = document.activeElement
            if (!isEditable(el) || e.ctrlKey || e.metaKey || e.altKey || e.isComposing) {
                last = null
                return
            }
            const now = Date.now()
            if (last && PAIRS[last] === e.key && now - lastTime <= TIMEOUT) {
                e.preventDefault()
                e.stopImmediatePropagation()
                document.execCommand("delete") // remove the first letter, already typed
                el.blur()
                last = null
                return
            }
            last = e.key in PAIRS ? e.key : null
            lastTime = now
        },
        true,
    )
})()
