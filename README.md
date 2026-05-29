### 🖥️ DevVault

##### DevVault is a secure, cloud-synchronized developer codebase manager designed for engineers to store, classify, and track their most critical code assets, configuration scripts, and architecture templates. Built using a feature-first Flutter architecture and driven by a real-time relational database backend, DevVault solves the chaos of lost solutions by giving developers a single, structured source of truth.

🌟 Core Features

📱 Mobile/Cross-Platform Client

* Real-Time Subscriptions: Leverages persistent PostgreSQL WebSockets to broadcast changes (inserts, updates, and erasures) instantly across active sessions.



* Contextual Overflow Fail-Safes: Adaptive UI constraints wrap text dynamically and handle extreme text layouts without viewport breakages.



* Destructive Safeguard Interceptors: Modular alert boxes intercept delete actions to prevent accidental data loss in cloud tables.



* Categorical Filter Chips: Interactive, horizontal list view matrices to sort your snippets dynamically by target runtime languages.



📸 Workspace Showcase

🔐 Secure Gateway,📑 Live Code Repository,🛠️ Form Validation Controls

\[Place Auth Screen Screenshot Here],\[Place Populated Dashboard Screenshot Here],\[Place Code Form Screenshot Here]



⚠️ Safety Confirmation,🟩 Session Erasure View,🗄️ Relational Cloud Sync

\[Place Delete Dialog Screenshot Here],\[Place Logout Screen Screenshot Here],\[Place Supabase Dashboard Screenshot Here]





🛠️ Tech Stack \& Dependencies

Core Frameworks

* UI Engine: Flutter (Material Design 3 dark paradigm)



* Language: Dart



* Automation Hub: Python 3 (System Control Scripts)



* Database Infrastructure: Supabase (Cloud PostgreSQL Engines)





Dependencies Tracker (pubspec.yaml)

* supabase\_flutter – Cloud routing client \& authentication gateway.



* flutter\_riverpod – State management framework.



* crypto \& uuid – ID generation frameworks.





📂 Architecture \& Directory Footprint

The system employs a standardized Feature-First Architectural Pattern to decouple operational states from layout configurations cleanly:



lib/

├── core/

│   ├── constants.dart       # Sanitized environment API keys

│   └── supabase\_client.dart # Core network initializations

├── features/

│   ├── auth/                # Sign-in gates \& session terminations

│   ├── dashboard/           # Multi-stream lists \& filtering chips

│   └── snippet\_editor/      # Data verification forms \& inputs

└── main.dart                # Application entry point \& active router



💾 Relational Database Schema

The database relies on a structured, relational PostgreSQL schema optimized for fast querying and clean relational constraints:



CREATE TABLE public.snippets (

&#x20; id uuid DEFAULT gen\_random\_uuid() PRIMARY KEY,

&#x20; user\_id uuid REFERENCES auth.users ON DELETE CASCADE NOT NULL,

&#x20; title text NOT NULL,

&#x20; code\_content text NOT NULL,

&#x20; language text NOT NULL,

&#x20; description text,

&#x20; created\_at timestamp with time zone DEFAULT timezone('utc'::text, now()) NOT NULL

);





🚀 Setup \& Installation Blueprint

Follow these steps to deploy a copy of DevVault on your local workstation:



1\. Prerequisite Installations

Ensure you have the [Flutter SDK](https://docs.flutter.dev/get-started/install) and [Python 3](https://www.python.org/downloads/) configured in your system path variables.



2\. Clone the System Files

git clone https://github.com/muslimraza9989-cmyk/muslim\_raza\_dev\_vault.git

cd dev\_vault



3\. Fetch Platform Dependencies



flutter pub get



4\. Configure Environmental API Secrets

Open lib/core/constants.dart and insert your personal Supabase Project parameters:



class AppConstants {

&#x20; static const String supabaseUrl = 'YOUR\_OWN\_SUPABASE\_PROJECT\_URL';

&#x20; static const String supabaseAnonKey = 'YOUR\_OWN\_SUPABASE\_ANON\_KEY';

}



5\. Launch the Application



flutter run

