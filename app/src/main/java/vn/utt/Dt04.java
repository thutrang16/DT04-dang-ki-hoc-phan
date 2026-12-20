package vn.utt;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.autoconfigure.flyway.FlywayMigrationStrategy;
import org.springframework.context.annotation.Bean;

@SpringBootApplication
public class Dt04 {
    public static void main(String[] args) { SpringApplication.run(Dt04.class, args); }

    @Bean
    FlywayMigrationStrategy checkTarget() {
        return flyway -> {
            try (var c = flyway.getConfiguration().getDataSource().getConnection();
                 var s = c.createStatement();
                 var r = s.executeQuery("SELECT DB_NAME(), ORIGINAL_LOGIN(), SERVERPROPERTY('ProductMajorVersion')")) {
                if (!r.next() || !"DT04".equals(r.getString(1)) || "sa".equalsIgnoreCase(r.getString(2))
                        || !"16".equals(r.getString(3))) {
                    throw new IllegalStateException("Requires DT04, SQL Server 2022 and a non-sa login");
                }
            } catch (java.sql.SQLException e) { throw new IllegalStateException(e); }
            flyway.migrate();
            flyway.validate();
        };
    }
}
