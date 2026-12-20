package vn.utt;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;
import java.util.Properties;

class BootstrapTest {
    @Test void migrationIsPackaged() throws Exception {
        try (var in = getClass().getResourceAsStream("/db/migration/V1__create_schema.sql")) {
            assertNotNull(in);
            assertTrue(new String(in.readAllBytes()).contains("CREATE SCHEMA dt04"));
        }
    }
    @Test void noImplicitSchemaChanges() throws Exception {
        var props = new Properties();
        try (var in = getClass().getResourceAsStream("/application.properties")) { props.load(in); }
        assertEquals("none", props.getProperty("spring.jpa.hibernate.ddl-auto"));
        assertEquals("true", props.getProperty("spring.flyway.clean-disabled"));
    }
}
