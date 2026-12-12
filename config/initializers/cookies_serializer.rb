# Be sure to restart your server when you modify this file.

# Serialize cookies (including the session) as JSON instead of Marshal so a
# leaked secret_key_base cannot be turned into remote code execution.
Rails.application.config.action_dispatch.cookies_serializer = :json
