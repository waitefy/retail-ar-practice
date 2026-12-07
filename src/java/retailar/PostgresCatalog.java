package retailar;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;
import java.util.Properties;

/** Читает каталог PostgreSQL и сохраняет подтверждённый выбор. */
final class PostgresCatalog {
    private static final String FIND_VARIANT = """
            SELECT p.product_id, p.name AS product_name, p.description, p.product_url,
                   v.variant_id, v.sku, v.net_weight_g,
                   s.shade_id, s.name AS shade_name, s.red, s.green, s.blue,
                   m.material_id, m.kind, m.title, m.url, vm.display_role, vm.display_order
            FROM variants AS v
            JOIN products AS p ON p.product_id = v.product_id
            JOIN shades AS s ON s.shade_id = v.shade_id
            LEFT JOIN variant_materials AS vm ON vm.variant_id = v.variant_id
            LEFT JOIN materials AS m ON m.material_id = vm.material_id
            WHERE v.variant_id = ?
            """;
    private static final String INSERT_SELECTION = "INSERT INTO selection_history (variant_id) VALUES (?)";

    private final String url;
    private final Properties credentials;

    private PostgresCatalog(String url, String user, String password) {
        this.url = url;
        this.credentials = new Properties();
        credentials.setProperty("user", user);
        if (password != null) {
            credentials.setProperty("password", password);
        }
    }

    static PostgresCatalog fromEnvironment() throws CatalogException {
        String url = System.getenv("RETAIL_AR_DB_URL");
        String user = System.getenv("RETAIL_AR_DB_USER");
        if (url == null || !url.startsWith("jdbc:postgresql:") || user == null || user.isBlank()) {
            throw new CatalogException("database_config_error",
                    "Задайте JDBC-адрес PostgreSQL и пользователя в RETAIL_AR_DB_URL и RETAIL_AR_DB_USER.");
        }
        return new PostgresCatalog(url, user, System.getenv("RETAIL_AR_DB_PASSWORD"));
    }

    Catalog loadVariantCatalog(String variantId) throws CatalogException {
        Catalog.requireVariantId(variantId);
        try (Connection connection = DriverManager.getConnection(url, credentials);
             var statement = connection.prepareStatement(FIND_VARIANT)) {
            statement.setString(1, variantId);
            try (ResultSet rows = statement.executeQuery()) {
                if (!rows.next()) {
                    throw new CatalogException("variant_not_found",
                            "Вариант " + variantId + " отсутствует в каталоге.");
                }
                return readCatalog(rows);
            }
        } catch (SQLException error) {
            throw new CatalogException("database_read_error", "Не удалось прочитать каталог PostgreSQL.");
        }
    }

    private Catalog readCatalog(ResultSet rows) throws SQLException {
        Product product = new Product(rows.getString("product_id"), rows.getString("product_name"),
                rows.getString("description"), rows.getString("product_url"));
        Shade shade = new Shade(rows.getString("shade_id"), rows.getString("shade_name"),
                rows.getInt("red"), rows.getInt("green"), rows.getInt("blue"));
        Variant variant = new Variant(rows.getString("variant_id"), product.productId(), shade.shadeId(),
                rows.getString("sku"), rows.getBigDecimal("net_weight_g"));
        var materials = new HashMap<String, Material>();
        var links = new ArrayList<VariantMaterial>();
        do {
            String materialId = rows.getString("material_id");
            if (materialId != null) {
                Material material = new Material(materialId, rows.getString("kind"),
                        rows.getString("title"), rows.getString("url"));
                materials.put(materialId, material);
                links.add(new VariantMaterial(variant.variantId(), materialId, rows.getString("display_role"),
                        rows.getBigDecimal("display_order").toBigIntegerExact()));
            }
        } while (rows.next());
        return new Catalog(Map.of(product.productId(), product), Map.of(variant.variantId(), variant),
                Map.of(shade.shadeId(), shade), materials, links);
    }

    void saveSelection(String variantId) throws CatalogException {
        try (Connection connection = DriverManager.getConnection(url, credentials);
             var statement = connection.prepareStatement(INSERT_SELECTION)) {
            statement.setString(1, variantId);
            statement.executeUpdate();
        } catch (SQLException error) {
            throw new CatalogException("database_write_error", "Не удалось сохранить выбор в PostgreSQL.");
        }
    }
}
