-- Grow Blox AutoFarm - AUTO EXECUTE
-- Cara pakai: taruh file ini di folder "autoexec" milik executor-mu.
-- Script utama diambil langsung dari repo GitHub-mu, jadi tiap kamu update
-- repo-nya, otomatis ikut terbaru saat Roblox dibuka (tidak perlu ganti file ini).

local SCRIPT_URL = "https://raw.githubusercontent.com/aurelmichi6-gif/autofarmgb/refs/heads/main/growblox11.lua"

-- Opsional: isi dengan GameId game-mu supaya script TIDAK ikut jalan di game lain.
-- Cara cek: buka game-nya, jalankan  print(game.GameId)  lalu salin angkanya ke sini.
-- Biarkan nil kalau mau jalan di semua game.
local ONLY_GAME_ID = nil

local MAX_TRIES = 5      -- berapa kali coba download kalau gagal
local RETRY_DELAY = 3    -- jeda antar percobaan (detik)

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local t0 = os.clock()
while not Players.LocalPlayer and os.clock() - t0 < 30 do task.wait(0.1) end

if ONLY_GAME_ID and game.GameId ~= ONLY_GAME_ID then return end

local G = (type(getgenv) == "function" and getgenv()) or _G

-- Cegah autoexec jalan dua kali di server yang sama.
if G.__GrowBloxAutoExec == game.JobId then return end
G.__GrowBloxAutoExec = game.JobId

task.spawn(function()
    task.wait(2) -- beri waktu game selesai memuat

    for attempt = 1, MAX_TRIES do
        local okGet, src = pcall(function() return game:HttpGet(SCRIPT_URL) end)
        if okGet and type(src) == "string" and #src > 0 then
            local fn, err = loadstring(src)
            if fn then
                local okRun, runErr = pcall(fn)
                if not okRun then warn("[AutoExec] Script error saat dijalankan: " .. tostring(runErr)) end
                return
            end
            warn("[AutoExec] Gagal compile script: " .. tostring(err))
            return
        end
        warn(("[AutoExec] Download gagal (percobaan %d/%d), coba lagi..."):format(attempt, MAX_TRIES))
        task.wait(RETRY_DELAY)
    end

    warn("[AutoExec] Tidak bisa mengunduh script dari GitHub. Cek koneksi atau link repo.")
end)
