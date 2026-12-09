<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (Schema::hasColumn('bmi_results', 'gender')) {
            return;
        }
        // Jenis kelamin yang dipilih saat pengecekan (dipakai menghitung berat ideal).
        // Kolom boleh kosong, jadi data dan admin Blade tim tidak terpengaruh.
        Schema::table('bmi_results', function (Blueprint $table) {
            $table->char('gender', 1)->nullable()->after('bmi_value');
        });
    }

    public function down(): void
    {
        if (Schema::hasColumn('bmi_results', 'gender')) {
            Schema::table('bmi_results', function (Blueprint $table) {
                $table->dropColumn('gender');
            });
        }
    }
};
