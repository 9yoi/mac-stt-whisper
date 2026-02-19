local rightOptionKeycode = 61
local isRecording = false
local recTask = nil

local wavPath = "/tmp/ptt.wav"
local outBase = "/tmp/ptt_out"
local model = os.getenv("HOME") .. "/.local/share/whisper/ggml-medium.bin"

-- Latency/quality tuning knobs (managed by scripts/04-set-latency-profile.sh)
local transcriptionDelaySeconds = 0.05
local whisperThreads = 8
local beamSize = 1
local bestOf = 1
local useNoFallback = true
local useNoTimestamps = true
local quietCliOutput = true
local useNoGpu = true

local function pasteText(s)
  if not s or s == "" then return end
  hs.pasteboard.setContents(s)
  hs.eventtap.keyStroke({"cmd"}, "v", 0)
end

local function buildWhisperArgs()
  local args = {
    "-m", model,
    "-f", wavPath,
    "-l", "en",
    "-t", tostring(whisperThreads),
    "-bs", tostring(beamSize),
    "-bo", tostring(bestOf),
    "-otxt",
    "-of", outBase
  }

  if useNoTimestamps then table.insert(args, "-nt") end
  if quietCliOutput then table.insert(args, "-np") end
  if useNoFallback then table.insert(args, "-nf") end
  if useNoGpu then table.insert(args, "-ng") end

  return args
end

local function transcribeAndPaste()
  local txtPath = outBase .. ".txt"
  os.remove(txtPath)

  hs.task.new("/opt/homebrew/bin/whisper-cli", function(code, stdout, stderr)
    if code ~= 0 then
      hs.alert.show("Transcription failed")
      return
    end

    local f = io.open(txtPath, "r")
    if not f then return end
    local text = f:read("*a")
    f:close()

    text = text:gsub("^%s+", ""):gsub("%s+$", "")
    pasteText(text)
  end, buildWhisperArgs()):start()
end

hs.eventtap.new({hs.eventtap.event.types.flagsChanged}, function(e)
  local keyCode = e:getKeyCode()
  local flags = e:getFlags()

  if keyCode ~= rightOptionKeycode then return false end

  if flags.alt and not isRecording then
    isRecording = true
    recTask = hs.task.new("/opt/homebrew/bin/sox", nil, {
      "-q", "-d",
      "-r", "16000",
      "-c", "1",
      wavPath
    })
    recTask:start()
  elseif (not flags.alt) and isRecording then
    isRecording = false
    if recTask then recTask:terminate() end
    hs.timer.doAfter(transcriptionDelaySeconds, transcribeAndPaste)
  end

  return false
end):start()

hs.alert.show("PTT ready: hold Right Option")
