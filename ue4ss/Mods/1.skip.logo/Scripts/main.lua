local PlayPreId, PlayPostId                                                                 -- Store hook IDs so we can unregister later
PlayPreId, PlayPostId = RegisterHook("/Script/MediaAssets.MediaPlayer:Play", function(Context) -- Hook MediaPlayer:Play to intercept video playback
  local Player = Context:get()                                                              -- Get the MediaPlayer instance from the hook context
  if not Player or not Player:IsValid() then return end                                     -- Exit if the player object is nil or invalid
  if not string.find(Player:GetFullName(), "logo_player", 1, true) then return end          -- Only target the intro logo player
  ExecuteWithDelay(50, function()                                                           -- Wait 50ms for the media player to initialize playback
    if not Player:IsValid() then return end                                                 -- Re-check that the player is still valid after the delay
    Player:SetRate(100.0)                                                                   -- Speed up playback rate to 100x
    Player:Seek(Player:GetDuration())                                                       -- Jump directly to the end of the video
  end)                                                                                      -- End delayed callback
  UnregisterHook("/Script/MediaAssets.MediaPlayer:Play", PlayPreId, PlayPostId)             -- Remove the hook after skipping the logo once
end)                                                                                        -- End hook callback
