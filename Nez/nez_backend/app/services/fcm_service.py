import firebase_admin
from firebase_admin import credentials, messaging
from typing import List, Optional, Dict
import logging
from app.core.config import settings
import logging
import os
import json

logger = logging.getLogger(__name__)


class FCMService:
    _initialized = False

    @classmethod
    def initialize(cls):
        """Initialize Firebase Admin SDK"""
        if cls._initialized:
            return

        try:
            # Option 1: Use service account JSON file
            cred_path = os.getenv("FIREBASE_SERVICE_ACCOUNT_PATH")
            if cred_path and os.path.exists(cred_path):
                cred = credentials.Certificate(cred_path)
                firebase_admin.initialize_app(cred)
                cls._initialized = True
                logger.info("Firebase Admin SDK initialized with service account file")
                return

            cred_json = settings.FIREBASE_SERVICE_ACCOUNT_JSON
            if cred_json:
                cred_dict = json.loads(cred_json)
                cred = credentials.Certificate(cred_dict)
                firebase_admin.initialize_app(cred)
                cls._initialized = True
                logger.info("Firebase Admin SDK initialized with service account JSON")
                return

            # Option 3: Use default credentials (for deployment environments)
            firebase_admin.initialize_app()
            cls._initialized = True
            logger.info("Firebase Admin SDK initialized with default credentials")

        except Exception as e:
            logger.warning(f"Failed to initialize Firebase Admin SDK: {e}")
            logger.warning("Push notifications will not be available")

    @classmethod
    def send_notification(
        cls,
        token: str,
        title: str,
        body: str,
        data: Optional[Dict[str, str]] = None,
        channel_id: Optional[str] = None,
    ) -> bool:
        """Send a push notification to a single device with high priority and channel mapping"""
        if not cls._initialized:
            cls.initialize()
        if not cls._initialized:
            logger.warning("Firebase not initialized, skipping notification")
            return False

        try:
            safe_data = {str(k): str(v) for k, v in (data or {}).items() if v is not None}
            target_channel = channel_id or "nez_general_high"
            
            android_config = messaging.AndroidConfig(
                priority="high",
                notification=messaging.AndroidNotification(
                    channel_id=target_channel,
                    sound="default",
                    priority="high",
                    default_sound=True,
                    default_vibrate_timings=True,
                ),
            )
            apns_config = messaging.APNSConfig(
                headers={"apns-priority": "10"},
                payload=messaging.APNSPayload(
                    aps=messaging.Aps(
                        sound="default",
                        badge=1,
                    ),
                ),
            )

            message = messaging.Message(
                notification=messaging.Notification(
                    title=title,
                    body=body,
                ),
                data=safe_data,
                android=android_config,
                apns=apns_config,
                token=token,
            )
            response = messaging.send(message)
            logger.info(f"Successfully sent message: {response}")
            return True
        except Exception as e:
            logger.error(f"Failed to send notification to {token}: {e}")
            return False

    @classmethod
    def send_multicast(
        cls,
        tokens: List[str],
        title: str,
        body: str,
        data: Optional[Dict[str, str]] = None,
        channel_id: Optional[str] = None,
    ) -> Dict[str, int]:
        """Send a high-priority push notification to multiple devices with channel mapping"""
        if not cls._initialized:
            cls.initialize()
        if not cls._initialized:
            logger.warning("Firebase not initialized, skipping multicast")
            return {"success": 0, "failure": len(tokens), "failed_tokens": []}

        if not tokens:
            return {"success": 0, "failure": 0, "failed_tokens": []}

        try:
            safe_data = {str(k): str(v) for k, v in (data or {}).items() if v is not None}
            target_channel = channel_id or "nez_general_high"

            android_config = messaging.AndroidConfig(
                priority="high",
                notification=messaging.AndroidNotification(
                    channel_id=target_channel,
                    sound="default",
                    priority="high",
                    default_sound=True,
                    default_vibrate_timings=True,
                ),
            )
            apns_config = messaging.APNSConfig(
                headers={"apns-priority": "10"},
                payload=messaging.APNSPayload(
                    aps=messaging.Aps(
                        sound="default",
                        badge=1,
                    ),
                ),
            )

            message = messaging.MulticastMessage(
                notification=messaging.Notification(
                    title=title,
                    body=body,
                ),
                data=safe_data,
                android=android_config,
                apns=apns_config,
                tokens=tokens,
            )
            if hasattr(messaging, "send_each_for_multicast"):
                response = messaging.send_each_for_multicast(message)
            else:
                response = messaging.send_multicast(message)
            logger.info(f"Sent multicast: {response.success_count} success, {response.failure_count} failure")
            
            failed_tokens = []
            if response.failure_count > 0:
                for idx, resp in enumerate(response.responses):
                    if not resp.success:
                        exc_str = str(resp.exception) if resp.exception else ""
                        # Only mark token for deletion if it is unregistered/invalid
                        if "Unregistered" in exc_str or "NotFound" in exc_str or "invalid" in exc_str.lower():
                            failed_tokens.append(tokens[idx])
                        logger.warning(f"FCM delivery failed for token {tokens[idx]}: {resp.exception}")

            return {
                "success": response.success_count,
                "failure": response.failure_count,
                "failed_tokens": failed_tokens
            }
        except Exception as e:
            logger.error(f"Failed to send multicast notification: {e}")
            return {"success": 0, "failure": len(tokens), "failed_tokens": []}

    @classmethod
    def send_to_topic(
        cls,
        topic: str,
        title: str,
        body: str,
        data: Optional[Dict[str, str]] = None
    ) -> bool:
        """Send a push notification to a topic"""
        if not cls._initialized:
            logger.warning("Firebase not initialized, skipping topic notification")
            return False

        try:
            message = messaging.Message(
                notification=messaging.Notification(
                    title=title,
                    body=body,
                ),
                data=data or {},
                topic=topic,
            )
            response = messaging.send(message)
            logger.info(f"Successfully sent message to topic {topic}: {response}")
            return True
        except Exception as e:
            logger.error(f"Failed to send notification to topic {topic}: {e}")
            return False
