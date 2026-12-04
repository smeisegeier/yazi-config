--- Follow the hovered symlink: cd into its real target if it's a directory,
--- otherwise reveal the target file in its real parent directory.

local hovered = ya.sync(function()
	local h = cx.active.current.hovered
	if h then
		return tostring(h.url), h.link_to ~= nil
	end
end)

local function notify(msg, level)
	ya.notify { title = "Follow symlink", content = msg, timeout = 3, level = level or "info" }
end

return {
	entry = function()
		local url, is_link = hovered()
		if not url then
			return
		end
		if not is_link then
			return notify("Not a symlink: " .. url, "warn")
		end

		local out, err = Command("realpath"):arg(url):stdout(Command.PIPED):output()
		if not out or not out.status.success then
			return notify("realpath failed: " .. tostring(err or out.stderr), "error")
		end
		local target = out.stdout:gsub("\n$", "")

		local cha = fs.cha(Url(target))
		if cha and cha.is_dir then
			ya.emit("cd", { target })
		else
			ya.emit("reveal", { target })
		end
		notify("→ " .. target)
	end,
}
