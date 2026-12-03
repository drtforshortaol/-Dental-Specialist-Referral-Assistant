# Dental Specialist Referral Assistant v0.1.43 one-button pilot

Use fictional Eaglesoft records on the doctor’s office PC. Extract the ZIP into its own folder and open index.html in Chrome. Keep the pilot tab selected when starting import. The current office referral app and the earlier two-button pilot can be opened separately.

## Create the desktop flow

1. In the Power Automate portal, go to **My flows → Desktop flows**. Select the working **Referral Helper Test**, choose **Save As**, and name the copy **Referral One Button Pilot**. Open that copy in Power Automate for desktop.
2. Add one **Text** input variable. Set its variable name and external name to **ReferralRequest**. Leave the familiar test pop-up in place for initial troubleshooting if needed. Remove the pop-up after the Chrome-launch test succeeds.
3. Keep the four existing Eaglesoft read actions. Keep the flow's default behavior of stopping on capture errors. Use **Set variable** after the reads to create **ReferralPacket** with these six lines.

       Eaglesoft Referral v1
       First Name: %AttributeValue%
       Last Name: %AttributeValue2%
       Birth Date: %AttributeValue3%
       Cellular Phone: %AttributeValue4%
       Referral Request: %ReferralRequest%

4. Set **Set clipboard text** to **%ReferralPacket%**.
5. Add **Focus window** after writing the clipboard. Choose **By title and/or class** and enter the capture title below. Then add **Send keys**, choose **By title and/or class**, and use the same title. This key tells the app to focus its hidden input. The title changes so the next action can check that focus reached the input.

       Window title: Referral capture %ReferralRequest% - Google Chrome
       Text to send: {F13}

6. Add **Wait** for one second, then **If window**. Set it to **By title and/or class**, enter the paste title below, and choose **Is focused**. Inside that condition, add **Send keys** with **By title and/or class** and the same paste title. Use the keystroke below. Use the actual Chrome caption suffix shown on the office PC if it differs from the example.

       Window title: Referral paste %ReferralRequest% - Google Chrome
       Text to send: {Control}({V})

7. After sending the paste keystroke, wait one second for Chrome to receive it. Finish with **Get clipboard text** and use **Clear clipboard contents** only if the returned text still equals **%ReferralPacket%**. Route errors from the Chrome handoff actions to this same cleanup so a focus failure still clears this capture when it remains on the clipboard. In the Chrome handoff actions, **On error → Continue flow run → Go to label** can route to a **Clipboard cleanup** label before **Get clipboard text**. Save the flow.

Both **Send keys** actions target one explicit Chrome window. A focus check that fails should skip the paste. The app also cancels the paste if Chrome loses focus after the receiver is ready.

## Read the import status

The app shows when Chrome receives F13. If the import times out, the message distinguishes a missing F13 signal from a missing paste. A successful Power Automate notification can also appear after clipboard cleanup, so check the referral fields and the app status to verify the transfer.

## Test on the office PC

1. With all three referral fields empty and a fictional **Edit Patient** record open, click **Import from Eaglesoft**. Accept the Chrome or Power Automate launch prompts if they appear. Keep those existing settings in place.
2. Verify the app fills Patient name, Date of birth and Patient phone, and displays **Patient details imported**. Compare the phone to **Cellular Phone** in Eaglesoft.
3. Try the button again with the fields still occupied. The form should preserve all three values. Use **Clear referral** before the next record.
4. Run a second fictional record with different names and date and a blank Cellular Phone. Verify the new values and empty Patient phone field.
5. With a blank referral, attempt import with **Edit Patient** closed. Check that the flow stops and the form stays empty. After the two-minute timeout, check that manual entry and retry work.
6. Interrupt a fictional run by switching away from the pilot tab before the paste. Check that the app remains blank. Open the pilot tab, wait for the attempt to finish or time out, and retry normally.

The app uses the paste event, checks a new request ID per run, protects existing form values, and clears its temporary input. Review or correct the populated patient details in the normal form before generating the referral.

Source and simulated checks cover launch arguments, paste-target focus, automatic field filling, invalid dates, stale data, blank phone, overwrite protection and timeout. Windows flow launch, title matching, physical keystrokes and end-to-end Eaglesoft capture require office-PC verification.

[Microsoft guidance for copying desktop flows](https://learn.microsoft.com/power-automate/desktop-flows/manage#copy-desktop-flows)

[Microsoft guidance for launch URLs](https://learn.microsoft.com/power-automate/desktop-flows/run-desktop-flows-url-shortcuts)

[Microsoft guidance for Send keys](https://learn.microsoft.com/power-automate/desktop-flows/actions-reference/mouseandkeyboard#send-keys)
