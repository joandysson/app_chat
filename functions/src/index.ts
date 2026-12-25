import * as functions from "firebase-functions/v1";

import {initializeApp} from "firebase-admin/app";
import {getMessaging} from "firebase-admin/messaging";

// Start writing Firebase Functions
// https://firebase.google.com/docs/functions/typescript

initializeApp();

exports.user = functions.firestore
    .document("chat/{msgId}")
    .onCreate((snap) => {
      return getMessaging().send({
        topic: "chat",
        notification: {
          title: snap.data().userName,
          body: snap.data().text,

        },
        android: {notification: {clickAction: "FLUTTER_NOTIFICATION_CLICK"}},
      });
    });
