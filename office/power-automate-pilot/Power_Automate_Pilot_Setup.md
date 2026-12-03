# Dental Specialist Referral Assistant v0.1.40 pilot

Use the doctor’s office PC and fictional Eaglesoft records. Extract the ZIP into a separate folder and open index.html in Chrome. Keep the pilot tab selected when clicking the two buttons and responding to launch prompts.

## Set up Referral Extract Pilot

1. In the Power Automate portal, go to **My flows → Desktop flows**. Select **Referral Helper Test**, choose **Save As**, and name the copy **Referral Extract Pilot**. Open the copy in Power Automate for desktop.
2. Add a **Text** input variable. Set both its variable name and external name to **ReferralRequest**.
3. Keep the four Eaglesoft read actions and their output variables. In **Set clipboard text**, use these six lines exactly.

       Eaglesoft Referral v1
       First Name: %AttributeValue%
       Last Name: %AttributeValue2%
       Birth Date: %AttributeValue3%
       Cellular Phone: %AttributeValue4%
       Referral Request: %ReferralRequest%

4. For the first test, keep the familiar pop-up so you can tell when Chrome launches the flow. Save the flow. Once the reads pass consistently, remove the test pop-up from this copy.
5. After **Set clipboard text**, return focus to the Chrome window with the pilot tab. Use a Chrome window selector targeted to the pilot page title, **Dental Specialist Referral Assistant Pilot**. If Chrome stays in the background, switch back to the pilot tab once the flow completion notification appears.

## Set up Referral Import Pilot

1. Create a desktop flow named **Referral Import Pilot**. Add a **Text** input with both its variable name and external name set to **ReferralRequest**.
2. Use **Get clipboard text**. Stop the flow before sending keys if the text lacks either the **Eaglesoft Referral v1** heading or the final line **Referral Request: %ReferralRequest%**. The app also checks these values.
3. Add **Send keys**. Choose **By title and/or class**, with this specific Chrome window title and the keys below. Verify the Chrome title format on the office PC. Use the per-request title so the flow targets the tab waiting for this capture.

       Window title: Referral import %ReferralRequest% - Google Chrome
       Text to send: {Control}({V})

4. Save. If Power Automate cannot find the window with that title, let the action stop and check that the pilot tab is still selected. Leave the foreground-window target unused.

## Run the workstation check

1. Open a fictional Eaglesoft **Edit Patient** record with a cellular number. In the pilot, choose **Extract from Eaglesoft**, confirm any launch prompt, and wait for the extraction flow to finish.
2. Choose **Import patient details** and confirm the second launch if prompted. Check the name, birth date and cell number in the form. Choose **Use reviewed details** to confirm, or **Cancel** to remove the preview.
3. With the confirmed details still in the form, try **Extract from Eaglesoft** again. Confirm the app stops and preserves the values.
4. Use **Clear referral**. Repeat with a different fictional record that has a blank cellular number. Check the new name and date and confirm that Patient phone is empty.
5. Start a fresh extraction and cancel its Power Automate launch. Try **Import patient details**. The old capture should produce no patient details.

The browser receives the paste event and clears its temporary field. The import button does not request browser clipboard access. Manual entry remains available. Use the existing referral app for normal office work during this fictional-record pilot.

[Microsoft documentation for desktop flow launch URLs](https://learn.microsoft.com/power-automate/desktop-flows/run-desktop-flows-url-shortcuts)

[Microsoft documentation for Send keys](https://learn.microsoft.com/power-automate/desktop-flows/actions-reference/mouseandkeyboard#send-keys)
