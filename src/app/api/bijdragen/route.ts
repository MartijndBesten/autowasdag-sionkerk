import { NextRequest, NextResponse } from "next/server";
import { createAdminClient } from "@/lib/supabase/admin";
import { createClient }      from "@/lib/supabase/server";

// Zelfde waarden als de statuskeuze in het beheerscherm (BijdragenClient)
const VALID_STATUSES = ["pending", "paid_cash", "paid_qr", "confirmed", "cancelled"];

export async function POST() {
  // Losse bijdragen zijn gesloten: de Autowasdag 2026 is afgelopen (zelfde melding als /api/aanmelden en /api/bijdrage).
  // De oude verwerking (opslaan in contribution_signups en bevestigingsmails naar het opgegeven adres) is bewust verwijderd,
  // zodat de route niet te misbruiken is voor spam of geautomatiseerde aanvragen. Terugzetten vraagt een nieuwe, beveiligde opzet
  // (bijvoorbeeld captcha en limiet per adres) en staat in de git-historie.
  return NextResponse.json(
    { error: "Bijdragen zijn gesloten. De Autowasdag 2026 is afgelopen. Houd deze website in de gaten voor informatie over een eventuele editie in 2027." },
    { status: 403 }
  );
}

export async function PATCH(req: NextRequest) {
  // Betaalstatus bijwerken (vanuit admin)
  try {
    // Auth: alleen ingelogde admins
    const sessionClient = await createClient();
    const { data: { user } } = await sessionClient.auth.getUser();
    if (!user) return NextResponse.json({ error: "Niet ingelogd." }, { status: 401 });
    const { data: adminUser } = await sessionClient.from("admin_users")
      .select("id").eq("id", user.id).eq("is_active", true).single();
    if (!adminUser) return NextResponse.json({ error: "Geen toegang." }, { status: 403 });

    const body = await req.json();
    const { id, status } = body;
    if (!id || !status) {
      return NextResponse.json({ error: "id en status zijn verplicht." }, { status: 400 });
    }
    if (typeof id !== "string" || !VALID_STATUSES.includes(status)) {
      return NextResponse.json({ error: "Ongeldige id of status." }, { status: 400 });
    }
    const supabase = createAdminClient() as any;
    const { error } = await supabase
      .from("contribution_signups")
      .update({ status, updated_at: new Date().toISOString() })
      .eq("id", id);
    if (error) throw error;
    return NextResponse.json({ ok: true });
  } catch (err) {
    console.error("[api/bijdragen PATCH]", err);
    return NextResponse.json({ error: "Opslaan mislukt." }, { status: 500 });
  }
}
