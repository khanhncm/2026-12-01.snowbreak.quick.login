local function Log(Msg)                                                                            -- Helper to print formatted log messages
  print(string.format("[SkipLogo] %s\n", Msg))                                                     -- Output prefixed message to console
end                                                                                                -- End Log helper
local function SafeName(Obj)                                                                       -- Helper to safely get an object's full name
  if not Obj or not Obj:IsValid() then return "nil" end                                            -- Return "nil" if object is missing or invalid
  return Obj:GetFullName()                                                                         -- Return the full UE object name
end                                                                                                -- End SafeName helper
local function LogPlayerState(Tag, Player)                                                         -- Helper to log MediaPlayer state
  if not Player or not Player:IsValid() then                                                       -- Check if player object is valid
    Log(string.format("%s: invalid player", Tag))                                                  -- Log invalid player warning
    return                                                                                         -- Exit early if invalid
  end                                                                                              -- End validity check
  local Name = Player:GetFullName()                                                                -- Get player's full name
  local Ready = tostring(Player:IsReady())                                                         -- Get whether media is ready
  local Playing = tostring(Player:IsPlaying())                                                     -- Get whether media is currently playing
  local Rate = tostring(Player:GetRate())                                                          -- Get current playback rate
  local Time = tostring(Player:GetTime())                                                          -- Get current playback timestamp
  local Duration = tostring(Player:GetDuration())                                                  -- Get total media duration
  Log(string.format("%s: %s | Ready=%s Playing=%s Rate=%s Time=%s Dur=%s", Tag, Name, Ready, Playing, Rate, Time, Duration)) -- Log all collected player state fields
end                                                                                                -- End LogPlayerState helper
RegisterHook("/Script/UMG.UserWidget:AddToViewport", function(Context)                             -- Hook widget creation to log UI elements
  local Widget = Context:get()                                                                     -- Get the UserWidget instance
  if not Widget or not Widget:IsValid() then return end                                            -- Exit if widget is nil or invalid
  Log(string.format("AddToViewport: %s | Class: %s", Widget:GetFullName(), Widget:GetClass():GetFullName())) -- Log widget name and class
end)                                                                                               -- End AddToViewport hook
RegisterHook("/Script/MediaAssets.MediaPlayer:OpenSource", function(Context, MediaSource)          -- Hook OpenSource to log media asset loads
  local Player = Context:get()                                                                     -- Get the MediaPlayer instance
  local Source = MediaSource:get()                                                                 -- Get the MediaSource asset
  Log(string.format("OpenSource: %s | Source: %s", SafeName(Player), SafeName(Source)))            -- Log player and source names
end)                                                                                               -- End OpenSource hook
RegisterHook("/Script/MediaAssets.MediaPlayer:OpenUrl", function(Context, Url)                     -- Hook OpenUrl to log media URL loads
  local Player = Context:get()                                                                     -- Get the MediaPlayer instance
  Log(string.format("OpenUrl: %s | Url: %s", SafeName(Player), tostring(Url:get())))               -- Log player name and URL string
end)                                                                                               -- End OpenUrl hook
RegisterHook("/Script/MediaAssets.MediaPlayer:Play", function(Context)                             -- Hook Play to detect and skip logo playback
  local Player = Context:get()                                                                     -- Get the MediaPlayer instance
  if not Player or not Player:IsValid() then return end                                            -- Exit if player is nil or invalid
  LogPlayerState("Play", Player)                                                                   -- Log initial state when Play is called
  local Name = Player:GetFullName()                                                                -- Get player's full name
  if not string.find(Name, "logo_player", 1, true) then return end                                 -- Only target the intro logo player
  ExecuteWithDelay(50, function()                                                                  -- Wait 50ms for playback to initialize
    if not Player:IsValid() then return end                                                        -- Re-check player validity after delay
    local RateOk = Player:SetRate(100.0)                                                           -- Speed up playback rate to 100x
    local Duration = Player:GetDuration()                                                          -- Get total duration of the video
    local SeekOk = Player:Seek(Duration)                                                           -- Jump directly to the end of the video
    Log(string.format("logo_player delayed fast-forward: SetRate(100)=%s Seek(Dur)=%s", tostring(RateOk), tostring(SeekOk))) -- Log whether SetRate and Seek succeeded
  end)                                                                                             -- End delayed callback
end)                                                                                               -- End Play hook
RegisterHook("/Script/MediaAssets.MediaPlayer:Pause", function(Context)                            -- Hook Pause to log pause events
  LogPlayerState("Pause", Context:get())                                                           -- Log player state on pause
end)                                                                                               -- End Pause hook
RegisterHook("/Script/MediaAssets.MediaPlayer:Close", function(Context)                            -- Hook Close to log close events
  LogPlayerState("Close", Context:get())                                                           -- Log player state on close
end)                                                                                               -- End Close hook
RegisterHook("/Script/MediaAssets.MediaPlayer:SetRate", function(Context, Rate)                    -- Hook SetRate to log playback rate changes
  local Player = Context:get()                                                                     -- Get the MediaPlayer instance
  Log(string.format("SetRate: %s | Rate=%s", SafeName(Player), tostring(Rate:get())))              -- Log player name and new rate
end)                                                                                               -- End SetRate hook
