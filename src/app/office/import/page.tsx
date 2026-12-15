import { createClient } from "@/lib/supabase/server";
import { fetchAllSites } from "@/lib/sites/fetch-all-sites";
import { ImportWizard } from "./import-wizard";

export default async function ImportPage() {
  const supabase = await createClient();
  const [{ data: projects }, { data: clients }, sites] = await Promise.all([
    supabase.from("projects").select("id, name, archived_at").order("name"),
    supabase.from("clients").select("id, name").order("name"),
    fetchAllSites(supabase),
  ]);

  return (
    <div className="flex flex-col gap-4">
      <h1 className="text-xl font-semibold">Import</h1>
      {/* Imported rows create new jobs, so only active projects are offered — same reasoning as jobs/page.tsx's activeProjects. */}
      <ImportWizard
        projects={(projects ?? []).filter((p) => !p.archived_at)}
        clients={clients ?? []}
        allSiteIds={sites.map((s) => s.id)}
      />
    </div>
  );
}
