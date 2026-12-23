// claude.ai: when the prompt box loses focus from the keyboard (jk/kj, Escape),
// focus the chat history so Tridactyl's j/k scroll it right away.
// Loaded on claude.ai by the tridactylrc (autocmd DocLoad claude\.ai js -r).
//
// Left alone: clicks (the mouse decides where focus goes) and switching to
// another window or app (focus comes back to the prompt as usual).
(() => {
    if (window.__triClaudeFocusChat) return
    window.__triClaudeFocusChat = true

    let lastMouseDown = 0
    document.addEventListener("mousedown", () => (lastMouseDown = Date.now()), true)

    // Same choice as the gc bind: the largest scrollable area is the conversation
    const focusChat = () => {
        const chat = [...document.querySelectorAll("*")]
            .filter(e => /auto|scroll/.test(getComputedStyle(e).overflowY) && e.scrollHeight > e.clientHeight)
            .sort((a, b) => b.clientWidth * b.clientHeight - a.clientWidth * a.clientHeight)[0]
        if (!chat) return
        chat.tabIndex = -1
        chat.focus({ preventScroll: true })
    }

    document.addEventListener(
        "focusout",
        e => {
            if (!e.target.isContentEditable || e.relatedTarget) return
            setTimeout(() => {
                const nothingFocused = !document.activeElement || document.activeElement === document.body
                const fromMouse = Date.now() - lastMouseDown < 500
                if (nothingFocused && !fromMouse && document.hasFocus()) focusChat()
            }, 0)
        },
        true,
    )
})()
