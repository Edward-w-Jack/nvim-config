local M = {}

function M.run_current_file()
    
    vim.api.nvim_command('silent! update')

    -- [Previous Logic: Get file info & Define commands]
    local file_path = vim.api.nvim_buf_get_name(0)
    local file_ext = vim.fn.expand("%:e")
    local commands = { py = "python3", sh = "bash", js = "node", lua = "lua" }
    local cmd = commands[file_ext]

    if not cmd then return end

    -- 1. Get the total screen dimensions
    local total_columns = vim.o.columns
    local total_lines = vim.o.lines

    -- 2. Reserve space for UI elements (Status bar at bottom, Tab bar at top)
    -- We'll set a vertical margin of 3 lines to ensure the status bar is clear
    local v_margin = 3
    local usable_height = total_lines - v_margin

    -- 3. Calculate window size (80% of the screen)
    local width = math.ceil(total_columns * 0.8)
    local height = math.ceil(usable_height * 0.8)

    -- 4. Center the window
    -- Vertical: Starting position 'row' should account for the gap at the top
    local row = math.ceil((usable_height - height) / 2)
    -- Horizontal: Center it normally
    local col = math.ceil((total_columns - width) / 2)

    local buf = vim.api.nvim_create_buf(false, true)
    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        row = row,
        col = col,
        style = "minimal",
        border = "rounded"
    })

    --- --- --- NEW LOGIC FOR CTRL+Q --- --- ---
    
    -- Map Ctrl+q in Terminal mode to close the window immediately
    -- <C-\><C-n> escapes terminal mode, then :q! closes the window
    vim.keymap.set('t', '<C-q>', [[<C-\><C-n>:q!<CR>]], { buffer = buf, silent = true })
    
    -- Also map it for Normal mode just in case you escape manually
    vim.keymap.set('n', '<C-q>', [[:q!<CR>]], { buffer = buf, silent = true })

    --- --- --- --- --- --- --- --- --- --- ---

    -- Run the command
    vim.fn.termopen(cmd .. " " .. file_path)
    
    -- Enter insert mode automatically so the terminal is "active"
    vim.cmd("startinsert")
end

vim.keymap.set('n', '<leader>r', M.run_current_file, {
    desc = "Run current file in floating terminal",
    silent = true
})

return M
