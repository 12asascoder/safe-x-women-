# SAFEX: Globally Scalable Intelligent Safety Ecosystem

AEGIS is a next-generation women's safety and smart mobility platform designed to provide proactive, autonomous, and seamlessly integrated protection. Unlike traditional SOS apps that rely on manual triggers, AEGIS uses spatial intelligence, hardware sensors, and deep integrations with civic infrastructure to keep users safe globally.

## 🌟 Mobile Client Features
* **Global Navigation & Multi-Modal Routing:** Intelligent, safety-optimized routing for walking, driving, and public transit using live mapping APIs.
* **Autonomous Threat Detection:** Passive monitoring using on-device sensors (`CoreMotion`). Automatically detects falls, erratic movement, or sudden impacts and triggers an escalation workflow without manual input.
* **Route Deviation & Anomaly Monitoring:** Geospatially tracks journeys and alerts guardians if a user deviates into a high-risk zone or experiences an abnormal stoppage during transit.
* **Privacy-First App Ecosystem:** Granular consent management with instant deep linking to reliable ride-hailing services (Uber/Lyft) and emergency dialers. 
* **Offline Risk Zone Caching:** Device-side storage of high-risk geospatial zones ensures danger warnings remain active even in low-connectivity areas or zero-network states.

---

## 🚀 Advanced Civic & Law Enforcement Integrations (System Vision)

To transform AEGIS from a standalone app into a holistic smart-city safety net, the platform's backend is architected to interface dynamically with municipal, federal, and transit emergency systems:

### 1. Direct ERSS (112) API Integration
Instead of relying solely on texting personal contacts, the AEGIS backend directly interfaces with the **Emergency Response Support System (ERSS)** (e.g., pan-India 112 network or 911 dispatch). 
* **How it works:** When a critical distress signal is triggered (e.g., via a double-shake or autonomous anomaly detection), an automated API payload is dispatched. This payload pushes the user’s exact GPS coordinates, battery level, live audio snippets, and demographic data straight to the local police control room's dashboard—bypassing the manual call queue to drastically reduce dispatch times.

### 2. Smart City Infrastructure & CCTV Hookups
AEGIS is designed to be an active node in the smart city fabric, communicating with existing connected public assets.
* **How it works:** If a user triggers an SOS on a monitored public street, the AEGIS backend cross-references the user's GPS with municipal camera registries to ping the nearest government-operated CCTV camera. That specific live feed is instantly highlighted with a red border on the police control center's monitoring wall, giving dispatchers immediate visual context of the threat.

### 3. Public Transit SOS Sync
AEGIS bridges the gap between personal safety and mass transit security by syncing with state transport corporations and Metro network APIs.
* **How it works:** During transit, the system continuously matches the user's live location against the real-time GPS telemetry of city buses or metro trains. If an alert is triggered while the user is inside a specific bus, an emergency override alert is flashed directly onto the driver’s dashboard and the central transit control room. This prompts the driver to halt the vehicle or keep the doors engaged until authorities intercept the route.

### 4. Tamper-Proof Digital Evidence for the Judiciary
A major hurdle in harassment or assault cases is the admissibility of digital evidence. AEGIS builds a secure cryptographic bridge between the incident and the legal system.
* **How it works:** Any audio or video recorded by the `EvidenceLocker` during an SOS event is instantly encrypted and cryptographically hashed (assigning it a unique digital fingerprint) directly on the device. This locked file is pushed directly to a secure government evidence vault (employing architecture similar to DigiLocker). Because it is hashed instantly upon recording, police and courts can verify with 100% certainty that the footage is authentic and unaltered.

### 5. Law Enforcement Geo-Fencing
To optimize dispatch, AEGIS collaborates with local police precincts to feed live patrol car telemetry into its routing matrix.
* **How it works:** When an SOS triggers, the system doesn't just alert a generic central control room. Using a spatial algorithm, it instantly pings the exact tablet/dashboard of the Police Control Room (PCR) van or patrol unit geographically closest to the victim. This peer-to-peer style dispatch cuts response times from minutes to mere seconds.

---

## 🛠 Setup & Installation

**Prerequisites:**
* Xcode 15.0+
* iOS 17.0+ Target Device or Simulator
* CocoaPods / Swift Package Manager (if applicable plugins are needed)
* XcodeGen (to generate the `.xcodeproj` file)

**Building the Project:**
1. Clone the repository to your local machine.
2. Navigate to the project directory: `cd AEGISAIApp`
3. Generate the Xcode project framework: `xcodegen generate`
4. Open the generated `AEGISAIApp.xcodeproj`.
5. Select your desired simulator or iOS device and press `Cmd + R` to build and run the application.

*Note: For full functionality of the `VoiceGuard` (audio recording) and `Background Location` features, ensure you run the app on a physical iOS device, as hardware sensors perform best outside of a simulated environment.*
